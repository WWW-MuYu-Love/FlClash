import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:freezed_annotation/freezed_annotation.dart'
    show EqualUnmodifiableListView;

import 'constant.dart';
import 'proxy_index.dart';
import 'string.dart';

List<Group> computeSort({
  required List<Group> groups,
  required ProxiesSortType sortType,
  required DelayMap delayMap,
  required Map<String, String> selectedMap,
  required String defaultTestUrl,
}) {
  return switch (sortType) {
    ProxiesSortType.none => [
      for (final group in groups) group.copyWith(all: group.all),
    ],
    ProxiesSortType.name => [
      for (final group in groups)
        group.copyWith(all: fastSortProxiesByName(group.all)),
    ],
    ProxiesSortType.delay => _sortGroupsByDelay(
      groups: groups,
      delayMap: delayMap,
      selectedMap: selectedMap,
      defaultTestUrl: defaultTestUrl,
    ),
  };
}

List<Group> _sortGroupsByDelay({
  required List<Group> groups,
  required DelayMap delayMap,
  required Map<String, String> selectedMap,
  required String defaultTestUrl,
}) {
  final ranksByUrl = <String, Map<String, int>>{};
  final result = <Group>[];
  for (final group in groups) {
    final testUrl = group.testUrl.takeFirstValid([defaultTestUrl]);
    final groupRanks = ranksByUrl[testUrl] ??= groupDelayRanks(
      groups: groups,
      testUrl: testUrl,
      selectedMap: selectedMap,
      delayMap: delayMap,
    );
    result.add(
      group.copyWith(
        all: fastSortProxiesByDelay(
          proxies: group.all,
          delayMap: delayMap,
          testUrl: testUrl,
          groupRanks: groupRanks,
        ),
      ),
    );
  }
  return result;
}

/// Built-in adapters whose delay probe always fails, so a timeout says nothing.
const _unprobeableProxyTypes = {
  'Reject',
  'RejectDrop',
  'Pass',
  'PassRule',
  'Rematch',
  'Compatible',
  'Dns',
};

List<Group> computeHideTimeout({
  required List<Group> groups,
  required List<Group> allGroups,
  required DelayMap delayMap,
  required Map<String, String> selectedMap,
  required String defaultTestUrl,
}) {
  List<Group>? updated;
  for (var g = 0; g < groups.length; g++) {
    final group = groups[g];
    final delays = delayMap[group.testUrl.takeFirstValid([defaultTestUrl])];
    final proxies = group.all;
    String? selectedName;
    List<Proxy>? visible;
    for (var i = 0; i < proxies.length; i++) {
      final proxy = proxies[i];
      final delay = delays?[proxy.name];
      if (proxy.unavailable == null && (delay == null || delay > 0)) {
        visible?.add(proxy);
        continue;
      }
      if (selectedName == null) {
        // Without a Core a computed group has only its pin.
        final pinned = selectedMap[group.name] ?? '';
        selectedName = (allGroups.getGroup(group.name) ?? group)
            .getCurrentSelectedName(pinned)
            .takeFirstValid([pinned]);
      }
      // A group's delay is its pick's, and hiding it would take away the only
      // way to choose the group where the mode does not show it on its own.
      if (proxy.name == selectedName ||
          allGroups.getGroup(proxy.name) != null ||
          _unprobeableProxyTypes.contains(proxy.type)) {
        visible?.add(proxy);
        continue;
      }
      visible ??= proxies.sublist(0, i);
    }
    if (visible == null || visible.isEmpty) {
      updated?.add(group);
      continue;
    }
    updated ??= groups.sublist(0, g);
    updated.add(group.copyWith(all: EqualUnmodifiableListView<Proxy>(visible)));
  }
  return updated == null ? groups : EqualUnmodifiableListView<Group>(updated);
}

SelectedProxyState getRealSelectedProxyState(
  SelectedProxyState state, {
  required List<Group> groups,
  required Map<String, String> selectedMap,
}) {
  if (state.proxyName.isEmpty) return state;
  final group = groups.getGroup(state.proxyName);
  final newState = state.copyWith(group: true);
  if (group == null) return newState;
  final currentSelectedName = group.getCurrentSelectedName(
    selectedMap[newState.proxyName] ?? '',
  );
  if (currentSelectedName.isEmpty) {
    return newState;
  }
  return getRealSelectedProxyState(
    newState.copyWith(proxyName: currentSelectedName, testUrl: group.testUrl),
    groups: groups,
    selectedMap: selectedMap,
  );
}

SelectedProxyState computeRealSelectedProxyState(
  String proxyName, {
  required List<Group> groups,
  required Map<String, String> selectedMap,
}) {
  return getRealSelectedProxyState(
    SelectedProxyState(proxyName: proxyName),
    groups: groups,
    selectedMap: selectedMap,
  );
}

extension SelectedProxyStateExt on SelectedProxyState {
  /// The URL its delays are tested with and kept under.
  String testUrlOr(String fallback) => testUrl.takeFirstValid([fallback]);
}

String delayTestKey(String testUrl, String proxyName) {
  return '$testUrl\u0000$proxyName';
}

DelayState computeProxyDelayState({
  required String proxyName,
  required String testUrl,
  required List<Group> groups,
  required Map<String, String> selectedMap,
  required DelayMap delayMap,
  Set<String> unavailable = const {},
}) {
  final state = computeRealSelectedProxyState(
    proxyName,
    groups: groups,
    selectedMap: selectedMap,
  );
  final delay = unavailable.contains(state.proxyName)
      ? delayTimedOutValue
      : delayMap[state.testUrlOr(testUrl)]?[state.proxyName];
  return DelayState(delay: delay ?? 0, group: state.group);
}

const _builtinOutbounds = {'DIRECT', 'REJECT', 'REJECT-DROP', 'PASS'};

Map<String, ({Proxy proxy, Group group})> _leafNodeEntries({
  required List<Group> groups,
  required Set<String> groupNames,
}) {
  final entries = <String, ({Proxy proxy, Group group})>{};
  final ranks = <String, int>{};
  // A flat card acts on the group it is bound to, so bind each node to the
  // group where a tap actually selects it: a manual group of plain nodes
  // first, then any manual group, then a computed group (a tap pins the
  // node there), and only last a group that cannot be picked at all.
  int rankOf(Group group) => switch (group.type) {
    GroupType.Selector => groupIsNodeOnly(group, groupNames) ? 0 : 1,
    GroupType.URLTest || GroupType.Fallback || GroupType.Smart => 2,
    GroupType.LoadBalance || GroupType.Relay => 3,
  };
  for (final group in groups) {
    final rank = rankOf(group);
    for (final proxy in group.all) {
      if (groupNames.contains(proxy.name)) continue;
      if (_builtinOutbounds.contains(proxy.name)) continue;
      if (rank < (ranks[proxy.name] ?? 1 << 30)) {
        ranks[proxy.name] = rank;
        entries[proxy.name] = (proxy: proxy, group: group);
      }
    }
  }
  return entries;
}

int countLeafNodes({
  required List<Group> groups,
  required Set<String> groupNames,
}) => _leafNodeEntries(groups: groups, groupNames: groupNames).length;

List<({Proxy proxy, Group group})> flatLeafNodes({
  required List<Group> groups,
  required Set<String> groupNames,
}) => _leafNodeEntries(groups: groups, groupNames: groupNames).values.toList();

/// The flat node folder follows the same sort as an unfolded group in the
/// list style; without it, switching the sort there changed nothing.
List<({Proxy proxy, Group group})> sortFlatLeafNodes(
  List<({Proxy proxy, Group group})> entries, {
  required ProxiesSortType sortType,
  required DelayMap delayMap,
  required String defaultTestUrl,
}) {
  return switch (sortType) {
    ProxiesSortType.none => entries,
    ProxiesSortType.name => [
      for (final proxy in fastSortProxiesByName([
        for (final entry in entries) entry.proxy,
      ]))
        entries.firstWhere((entry) => entry.proxy.name == proxy.name),
    ],
    ProxiesSortType.delay =>
      [...entries]..sort((a, b) {
        int rank(({Proxy proxy, Group group}) entry) {
          final delay = entry.proxy.unavailable != null
              ? delayTimedOutValue
              : delayMap[entry.group.testUrl.takeFirstValid([
                      defaultTestUrl,
                    ])]?[entry.proxy.name] ??
                    0;
          return switch (delay) {
            > 0 => delay,
            0 => 1 << 30,
            delayTimedOutValue => (1 << 30) + 1,
            _ => (1 << 30) + 2,
          };
        }

        return rank(a).compareTo(rank(b));
      }),
  };
}

bool groupIsNodeOnly(Group group, Set<String> groupNames) {
  if (group.all.isEmpty) return false;
  return group.all.every((proxy) => !groupNames.contains(proxy.name));
}

List<Group> filterGroupsByFolder(
  List<Group> groups,
  ProxyFolder folder,
  Set<String> groupNames,
) {
  return switch (folder) {
    ProxyFolder.all => groups,
    ProxyFolder.strategy =>
      groups.where((group) => !groupIsNodeOnly(group, groupNames)).toList(),
    ProxyFolder.nodes =>
      groups.where((group) => groupIsNodeOnly(group, groupNames)).toList(),
    ProxyFolder.leafNodes => const [],
  };
}
