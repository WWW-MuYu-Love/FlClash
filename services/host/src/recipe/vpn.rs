//! What the VPN is set up with where the system does it, not the Core.

use std::net::{IpAddr, Ipv4Addr, Ipv6Addr};

use rusqlite::Connection;
use serde_json::{json, Value as Json};

use super::modules::{bypasses, edited, read_all, routes, Module};
use super::overrides::texts;
use super::patch::{credentials, private_routes};
use super::{installed, HostFacts};
use crate::settings::Settings;
use crate::Result;

/// The first and the last address.
type Range = (u128, u128);

pub(crate) fn enabled_modules(conn: &Connection, settings: &Settings) -> Result<Vec<Json>> {
    let mut modules = installed(conn, settings)?;
    modules.retain(|row| row["enabled"] == 1);
    Ok(modules)
}

/// As `VpnOptions` in `lib/models/core.dart` reads it.
pub(crate) fn options(
    host: &HostFacts,
    settings: &Settings,
    rows: &[Json],
    fake_ip: &[String],
    warnings: &mut Vec<String>,
) -> Json {
    let modules = &read_all(host, rows, warnings);
    let (vpn, network) = (settings.vpn(), settings.network());
    let tun = settings.patch().group("tun");
    let bypass = owned(&network["bypassDomain"]);
    let mut bypass = match bypasses(modules) {
        Some(edit) => edited(bypass, &edit),
        None => bypass,
    };
    // The loopback peer must reach the tunnel: the system proxy bypasses
    // it, and exclude-local-networks (a system-level exclusion the host
    // route cannot carve back) gives way while the loopback is on.
    let loopback = loopback_active(vpn.json(), &host.os);
    if let Some((peer, _)) = loopback {
        if vpn["systemProxy"] == true && !bypass.iter().any(|host| host == &peer.to_string()) {
            bypass.push(peer.to_string());
        }
    }
    // Android's `setHttpProxy` cannot carry credentials, so a port that asks
    // for them is left to the TUN.
    let has_open_port = credentials(settings).is_empty();
    let routes = routed(settings, modules, fake_ip);
    json!({
        "enable": vpn["enable"] == true && !host.developer_build,
        "systemProxy": vpn["systemProxy"] == true && has_open_port && !host.developer_build,
        "accessControlProps": vpn["accessControlProps"],
        "allowBypass": vpn["allowBypass"],
        "bypassDomain": bypass,
        "tunnel": tunnel(vpn.json(), tun.json(), routes, &host.os),
        "iosIncludeAllNetworks": vpn["iosIncludeAllNetworks"] == true,
        "iosExcludeLocalNetworks": vpn["iosExcludeLocalNetworks"] == true && loopback.is_none(),
        "iosExcludeCellularServices": vpn["iosExcludeCellularServices"] == true,
        "iosExcludeApns": vpn["iosExcludeApns"] == true,
        "iosEnforceRoutes": vpn["iosEnforceRoutes"] == true,
        "iosLoopbackDevice": vpn["iosLoopbackDevice"] == true,
        "iosLoopbackAddress": vpn["iosLoopbackAddress"],
    })
}

/// HarmonyOS refuses more of either.
const OHOS_MTU: i64 = 1500;
const OHOS_ROUTES: usize = 1024;

const IPV6_ADDRESS: &str = "fdfe:dcba:9876::1/126";

/// The Core answers DNS at the address after the interface's own, which has to
/// reach it whatever the user routes.
pub(crate) fn tunnel(vpn: &Json, tun: &Json, mut routes: Vec<String>, os: &str) -> Json {
    let has_ipv6 = vpn["ipv6"] == true;
    let is_ohos = os == "ohos";
    // iOS and HarmonyOS leave what a VPN does not take to the network below it, around the VPN.
    let leaks = os == "ios" || is_ohos && routes.len() < OHOS_ROUTES;
    let refuses_ipv6 = !has_ipv6 && leaks && routes.iter().any(|route| route.contains(':'));
    let mut families = vec![(32, "inet4Address", "198.18.0.1/30")];
    if has_ipv6 {
        families.push((128, "inet6Address", IPV6_ADDRESS));
    } else if !refuses_ipv6 {
        routes.retain(|route| !route.contains(':'));
    }
    let (mut addresses, mut servers) = (vec![], vec![]);
    for (bits, key, default) in families {
        let own = vpn[key].as_str().filter(|text| !text.trim().is_empty());
        let text = own.unwrap_or(default);
        let Some(server) = server_beside(text, bits) else {
            return json!({"refused": "address", "address": text});
        };
        let leads_there = |route: &String| {
            let Some((family, (first, last))) = parse(route) else {
                return false;
            };
            family == bits && (first..=last).contains(&server)
        };
        let is_routed = text == default || routes.iter().any(leads_there);
        let server = address_of(bits, server);
        if !is_routed {
            routes.push(format!("{server}/{bits}"));
        }
        addresses.push(text.to_owned());
        servers.push(server.to_string());
    }
    if refuses_ipv6 {
        addresses.push(IPV6_ADDRESS.to_owned());
    }
    // The host route carves the peer out of excluded ranges already subtracted.
    // A peer inside the tunnel's own address space, or equal to a DNS
    // server, would collide with the interface, so it is dropped.
    let loopback = loopback_active(vpn, os).filter(|(peer, prefix)| {
        let value = u128::from(u32::from(*peer));
        let host_mask = (1u128 << (32 - prefix)) - 1;
        let peer_net = (value & !host_mask, value | host_mask);
        !servers.iter().any(|server| server == &peer.to_string())
            && !addresses.iter().any(|address| {
                parse(address).is_some_and(|(family, range)| {
                    family == 32 && range.0 <= peer_net.1 && peer_net.0 <= range.1
                })
            })
    });
    if let Some((peer, prefix)) = loopback {
        addresses.push(interface_beside(peer, prefix, &addresses));
        let host_route = format!("{peer}/32");
        if !routes.contains(&host_route) {
            routes.push(host_route);
        }
    }
    if is_ohos && routes.len() > OHOS_ROUTES {
        return json!({"refused": "routes", "limit": OHOS_ROUTES, "count": routes.len()});
    }
    let most = if is_ohos { OHOS_MTU } else { i64::MAX };
    let hijacked = match vpn["dnsHijacking"] == true {
        true => vec!["0.0.0.0".to_owned()],
        false => servers.clone(),
    };
    let mut tunnel = json!({
        "addresses": addresses,
        "dns": servers,
        "routes": routes,
        "mtu": tun["mtu"].as_i64().map(|mtu| mtu.min(most)),
        "hijackedDns": hijacked,
        "congestionController": tun["congestion-controller"],
    });
    if refuses_ipv6 {
        tunnel["refuseIpv6"] = true.into();
    }
    if let Some((peer, _)) = loopback {
        tunnel["loopbackAddress"] = peer.to_string().into();
    }
    tunnel
}

fn loopback_active(vpn: &Json, os: &str) -> Option<(Ipv4Addr, u8)> {
    (os == "ios" && vpn["iosLoopbackDevice"] == true)
        .then(|| loopback_peer(vpn["iosLoopbackAddress"].as_str().unwrap_or_default()))
        .flatten()
}

/// Only RFC 1918 space, subnet included: reflecting a public address, the
/// tunnel's own 198.18.0.0/15 benchmark range or a DNS server would hijack
/// that address's traffic into this device. A bare address means its /24;
/// a CIDR prefix names the subnet the interface address is taken from.
fn loopback_peer(text: &str) -> Option<(Ipv4Addr, u8)> {
    let text = text.trim();
    let (address, prefix) = match text.split_once('/') {
        Some((address, prefix)) => {
            let parsed: u8 = prefix.parse().ok()?;
            (address, (prefix == parsed.to_string()).then_some(parsed)?)
        }
        None => (text, 24),
    };
    let peer: Ipv4Addr = address.parse().ok()?;
    if address != peer.to_string() || prefix > 32 {
        return None;
    }
    let [first, second, _, _] = peer.octets();
    // The widest prefix whose subnet still lies inside the private block.
    let block_prefix = match (first, second) {
        (10, _) => 8,
        (172, 16..=31) => 12,
        (192, 168) => 16,
        _ => return None,
    };
    if prefix < block_prefix {
        return None;
    }
    if prefix < 31 {
        let host_mask = (1u32 << (32 - prefix)) - 1;
        let host = u32::from(peer) & host_mask;
        if host == 0 || host == host_mask {
            return None;
        }
    }
    Some((peer, prefix))
}

/// Another host of the peer's subnet: the first hosts of it, skipping the
/// peer and any address already taken. A /32 peer has no subnet-mate, so
/// the interface takes a neighbour of its /24 under the /32 mask.
fn interface_beside(peer: Ipv4Addr, prefix: u8, addresses: &[String]) -> String {
    let taken: Vec<Ipv4Addr> = addresses
        .iter()
        .filter_map(|text| text.split('/').next()?.parse().ok())
        .collect();
    let value = u32::from(peer);
    let candidates: Vec<u32> = if prefix == 32 {
        let [a, b, c, last] = peer.octets();
        [if last == 1 { 2 } else { 1 }, 1, 2, 3]
            .into_iter()
            .map(|host| u32::from(Ipv4Addr::new(a, b, c, host)))
            .collect()
    } else {
        let host_mask = (1u32 << (32 - prefix)) - 1;
        let network = value & !host_mask;
        let first = if prefix == 31 { 0 } else { 1 };
        (first..=first + 2)
            .filter(|host| *host <= host_mask && (prefix == 31 || *host < host_mask))
            .map(|host| network + host)
            .collect()
    };
    let own = candidates
        .into_iter()
        .map(Ipv4Addr::from)
        .find(|own| *own != peer && !taken.contains(own))
        .unwrap_or(peer);
    format!("{own}/{prefix}")
}

/// The address after the one in `text`, where an interface can have both.
fn server_beside(text: &str, bits: u32) -> Option<u128> {
    let (address, prefix) = text.split_once('/')?;
    let (family, own) = number(address.parse().ok()?);
    let mask = host_mask(bits.checked_sub(prefix.parse().ok()?)?);
    let host = own & mask;
    let has_room = match bits {
        32 => host > 0 && host + 1 < mask,
        _ => host < mask,
    };
    let is_usable = |value| match address_of(bits, value) {
        IpAddr::V6(address) if address.to_ipv4_mapped().is_some() => false,
        ip => !ip.is_unspecified() && !ip.is_loopback() && !ip.is_multicast(),
    };
    (family == bits && has_room && is_usable(own) && is_usable(own + 1)).then(|| own + 1)
}

/// Without what neither service of the app's reads as the rest is set.
pub(crate) fn effective(options: &Json) -> Json {
    if options["enable"] != true {
        return Json::Null;
    }
    let mut options = options.clone();
    if options["systemProxy"] != true {
        options["bypassDomain"] = Json::Null;
    }
    for key in [
        "iosIncludeAllNetworks",
        "iosExcludeLocalNetworks",
        "iosExcludeCellularServices",
        "iosExcludeApns",
        "iosEnforceRoutes",
        "iosLoopbackDevice",
        "iosLoopbackAddress",
    ] {
        options[key] = Json::Null;
    }
    let access = &mut options["accessControlProps"];
    *access = match access["enable"] == true {
        true if access["mode"] == "acceptSelected" => json!([true, access["acceptList"]]),
        true => json!([false, access["rejectList"]]),
        false => Json::Null,
    };
    options
}

fn owned(list: &Json) -> Vec<String> {
    texts(list).map(str::to_owned).collect()
}

fn routed(settings: &Settings, modules: &[Module], fake_ip: &[String]) -> Vec<String> {
    let tun = settings.patch().group("tun");
    let (added, edit) = routes(modules);
    let mut included = owned(&tun["route-address"]);
    if !included.is_empty() {
        included.extend(added);
    }
    let replaced = edit.as_ref().is_some_and(|edit| edit.replace);
    let mut excluded = owned(&tun["route-exclude-address"]);
    if let Some(edit) = &edit {
        excluded = edited(excluded, edit);
    }
    if !replaced && settings.network()["bypassPrivateRoute"] == true {
        excluded.extend(private_routes(fake_ip));
    }
    let mut routes = subtract(&included, &excluded);
    let names_ipv6 = included.is_empty() || included.iter().any(|route| route.contains(':'));
    if settings.vpn()["ipv6"] != true && !names_ipv6 {
        routes.retain(|route| !route.contains(':'));
    }
    routes
}

/// The addresses of `included` that `excluded` leaves, as the fewest blocks
/// that cover them, IPv4 first. A family `included` names no block of counts
/// as whole. What does not parse is ignored.
pub(super) fn subtract(included: &[impl AsRef<str>], excluded: &[impl AsRef<str>]) -> Vec<String> {
    let mut blocks = vec![];
    for bits in [32, 128] {
        let mut whole = ranges(bits, included);
        if whole.is_empty() {
            whole.push((0, u128::MAX >> (128 - bits)));
        }
        for range in left(whole, ranges(bits, excluded)) {
            cover(bits, range, &mut blocks);
        }
    }
    blocks
}

fn ranges(bits: u32, blocks: &[impl AsRef<str>]) -> Vec<Range> {
    let parsed = blocks.iter().filter_map(|block| parse(block.as_ref()));
    let own = parsed.filter(|(family, _)| *family == bits);
    merged(own.map(|(_, range)| range).collect())
}

fn parse(block: &str) -> Option<(u32, Range)> {
    let (address, prefix) = block.split_once('/')?;
    let (bits, value) = number(address.trim().parse().ok()?);
    let mask = host_mask(bits.checked_sub(prefix.trim().parse().ok()?)?);
    Some((bits, (value & !mask, value | mask)))
}

fn number(address: IpAddr) -> (u32, u128) {
    match address {
        IpAddr::V4(address) => (32, u32::from(address).into()),
        IpAddr::V6(address) => (128, address.into()),
    }
}

fn address_of(bits: u32, value: u128) -> IpAddr {
    match u32::try_from(value) {
        Ok(value) if bits == 32 => Ipv4Addr::from(value).into(),
        _ => Ipv6Addr::from(value).into(),
    }
}

fn host_mask(host: u32) -> u128 {
    1u128.checked_shl(host).map_or(u128::MAX, |size| size - 1)
}

fn merged(mut ranges: Vec<Range>) -> Vec<Range> {
    ranges.sort_unstable();
    let mut merged: Vec<Range> = vec![];
    for (start, end) in ranges {
        match merged.last_mut() {
            Some(last) if start <= last.1.saturating_add(1) => last.1 = last.1.max(end),
            _ => merged.push((start, end)),
        }
    }
    merged
}

fn left(included: Vec<Range>, excluded: Vec<Range>) -> Vec<Range> {
    let mut left = vec![];
    let mut cuts = excluded.into_iter().peekable();
    for (start, end) in included {
        let mut rest = Some(start);
        while let (Some(start), Some(&(from, to))) = (rest, cuts.peek()) {
            if from > end {
                break;
            }
            if from > start {
                left.push((start, from - 1));
            }
            rest = (to < end).then(|| start.max(to.saturating_add(1)));
            if rest.is_some() {
                cuts.next();
            }
        }
        left.extend(rest.map(|start| (start, end)));
    }
    left
}

fn cover(bits: u32, (start, end): Range, blocks: &mut Vec<String>) {
    let mut next = Some(start).filter(|start| *start <= end);
    while let Some(start) = next {
        let aligned = start.trailing_zeros().min(bits);
        let fits = (end - start).checked_add(1).map_or(128, u128::ilog2);
        let host = aligned.min(fits);
        blocks.push(format!("{}/{}", address_of(bits, start), bits - host));
        let size = 1u128.checked_shl(host);
        next = size.and_then(|size| start.checked_add(size));
        next = next.filter(|start| *start <= end);
    }
}
