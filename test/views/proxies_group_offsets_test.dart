import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/views/proxies/common.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezed_annotation/freezed_annotation.dart'
    show EqualUnmodifiableListView;

Group _group(String name) => Group(type: GroupType.Selector, name: name);

void main() {
  test('group offsets share a row only when both columns and the gap fit', () {
    expect(getGroupColumns(ViewMode.mobile, 1440, 12), 1);
    expect(getGroupColumns(ViewMode.desktop, 731, 12), 1);
    expect(getGroupColumns(ViewMode.desktop, 732, 12), 2);
    expect(getGroupColumns(ViewMode.desktop, 1104, 12), 3);
    expect(getGroupColumns(ViewMode.desktop, 1800, 12), 3);
  });

  test('a filtered list measures only preceding groups in the same column', () {
    final measured = <String>[];
    final groups = ['a', 'c', 'd', 'f', 'g', 'i'].map(_group).toList();
    double offset(String name) => groupOffset(
      groups: groups,
      groupName: name,
      groupColumns: 2,
      extentOf: (group) {
        measured.add(group.name);
        return group.name == 'c' ? 120 : 80;
      },
    );

    expect(offset('c'), 0);
    expect(offset('i'), 200);
    expect(measured, ['c', 'f']);
  });

  test('a missing group falls back to the top without measuring any rows', () {
    for (final groups in [
      <Group>[],
      [_group('b')],
    ]) {
      expect(
        groupOffset(
          groups: groups,
          groupName: 'a',
          groupColumns: 1,
          extentOf: (_) => fail('no group precedes a missing target'),
        ),
        0,
      );
    }
  });

  test('card style offsets follow folded pairs and unfolded rows', () {
    final groups = ['a', 'b', 'c', 'd', 'e'].map(_group).toList();
    double offset(String name, Set<String> unfolded) => iconGroupOffset(
      groups: groups,
      groupName: name,
      isUnfolded: (group) => unfolded.contains(group.name),
      foldedExtent: 100,
      unfoldedExtentOf: (_) => 300,
    );
    // All folded: pairs (a,b), (c,d), (e).
    expect(offset('a', {}), 0);
    expect(offset('b', {}), 0);
    expect(offset('c', {}), 100);
    expect(offset('e', {}), 200);
    // b unfolded: pair (a), row b, pair (c,d), pair (e).
    expect(offset('b', {'b'}), 100);
    expect(offset('c', {'b'}), 400);
    expect(offset('e', {'b'}), 500);
    expect(offset('missing', {}), 0);
  });

  test('proxyIndexFinder and selectedRowOffset track reordered proxies', () {
    final reordered = EqualUnmodifiableListView<Proxy>(const [
      Proxy(name: 'n3', type: 'ss'),
      Proxy(name: 'n1', type: 'ss'),
      Proxy(name: 'n0', type: 'ss'),
      Proxy(name: 'n2', type: 'ss'),
    ]);

    final finder = proxyIndexFinder(reordered);
    expect(finder(const ValueKey<String>('n3')), 0);
    expect(finder(const ValueKey<String>('n2')), 3);
    expect(finder(const ValueKey<String>('missing')), isNull);
    expect(finder(const ValueKey<int>(1)), isNull);

    expect(
      selectedRowOffset(
        proxies: reordered,
        selectedProxyName: 'n2',
        columns: 2,
        rowExtent: 80,
      ),
      80,
    );
    expect(
      selectedRowOffset(
        proxies: reordered,
        selectedProxyName: null,
        columns: 2,
        rowExtent: 80,
      ),
      isNull,
    );
  });
}
