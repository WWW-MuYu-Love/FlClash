use std::io::{self, Read};
use std::path::Path;
use std::time::Duration;

use concord_proto::{ApiError, ErrorData};
use flate2::read::{MultiGzDecoder, ZlibDecoder};
use hyper::{HeaderMap, Method};

use super::Answer;
use crate::net::{Net, Request, Timeout};

pub(crate) const LARGEST: u64 = 128 * 1024 * 1024;
const TIMEOUT: Duration = Duration::from_secs(20);

/// Leaves the body in `file`, and answers the headers. Where the Core's
/// port cannot be reached, or will not carry the request, it is asked for
/// direct instead: a subscription or a script must still update while the
/// tunnel is up, and its server may refuse the node it would leave by.
pub(crate) async fn get(
    net: &Net,
    url: &str,
    headers: Vec<(String, String)>,
    file: &Path,
    largest: u64,
) -> Answer<HeaderMap> {
    let proxied = net.proxied();
    match once(net, url, headers.clone(), file, largest, false).await {
        Err(error) if proxied && unreached(&error) => {
            once(net, url, headers, file, largest, true).await
        }
        answer => answer,
    }
}

async fn once(
    net: &Net,
    url: &str,
    headers: Vec<(String, String)>,
    file: &Path,
    largest: u64,
    direct: bool,
) -> Answer<HeaderMap> {
    let mut request = Request::new(Method::GET, url, Timeout::Whole(TIMEOUT));
    request.headers = headers;
    request.goes_direct = direct;
    let reply = net.download(request, file, largest).await?;
    if !reply.status.is_success() {
        return Err(reply.refused());
    }
    Ok(reply.headers)
}

/// The Core's port itself, not the server beyond it: an answer from the
/// server, even a refusal, is the answer.
fn unreached(error: &ApiError) -> bool {
    let ErrorData::Rejected { reason, .. } = &error.data else {
        return false;
    };
    match reason.as_deref() {
        Some("request_timeout") => true,
        Some("request_connection") => {
            error.message.starts_with("the Core's port:")
                || error.message.starts_with("the Core answered")
        }
        _ => false,
    }
}

/// Some servers send a gzip or zlib body without saying so.
pub(crate) fn unlabeled(body: &[u8], largest: u64) -> Answer<Option<Vec<u8>>> {
    match *body {
        [0x1f, 0x8b, ..] => inflate(MultiGzDecoder::new(body), largest),
        [0x78, flags, ..] if u16::from_be_bytes([0x78, flags]).is_multiple_of(31) => {
            inflate(ZlibDecoder::new(body), largest)
        }
        _ => Ok(None),
    }
}

fn inflate(decoder: impl Read, largest: u64) -> Answer<Option<Vec<u8>>> {
    let mut inflated = vec![];
    let read: io::Result<_> = decoder.take(largest + 1).read_to_end(&mut inflated);
    if inflated.len() as u64 > largest {
        let size = largest >> 20;
        return Err(failed(format!("the response is larger than {size} MiB")));
    }
    Ok(read.ok().map(|_| inflated))
}

fn failed(reason: impl ToString) -> ApiError {
    ApiError::unavailable("download", reason.to_string())
}
