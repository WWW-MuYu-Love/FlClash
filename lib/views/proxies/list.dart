import 'dart:math';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'card.dart';
import 'common.dart';
import 'icon_card.dart';
import 'unfold.dart';

const _headerInset = 10.0;
const _headerButtonInset = 4.0;
const _liftDistance = 16.0;
const _folderBarHeight = 40.0;
const _folderPillIconGap = 2.0;
const _folderPillCountGap = 1.0;
const _folderPillIconSize = 14.0;
const _flatNodeColumns = 2;
const _lastRowGrowth = _headerInset - proxyGridSpacing;

class ProxiesListView extends ConsumerWidget {
  const ProxiesListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final groups = ref.watch(
      proxiesListStateProvider.select((state) => state.groups),
    );
    final isSearching = ref.watch(
      queryProvider(
        QueryTag.proxies,
      ).select((query) => SearchQuery(query).isNotEmpty),
    );
    return NullStatusSwitcher(
      isEmpty: groups.isEmpty,
      isSearching: isSearching,
      nullStatus: NullStatus(
        illustration: NullStatusIllustration.proxies,
        label: appLocalizations.nullTip(appLocalizations.proxies),
      ),
      child: _GroupList(groups),
    );
  }
}

class _GroupList extends ConsumerStatefulWidget {
  final List<Group> groups;

  const _GroupList(this.groups);

  @override
  ConsumerState<_GroupList> createState() => _GroupListState();
}

class _GroupListState extends ConsumerState<_GroupList> {
  late final ScrollController _controller;
  int _columns = 1;
  int _groupColumns = 1;
  double _gap = 0;
  double _headerHeight = 0;
  ProxyFolder _folder = ProxyFolder.all;
  int _folderDirection = 1;
  final Map<ProxyFolder, ScrollController> _folderControllers = {};
  List<Group> _shownGroups = const [];

  @override
  void initState() {
    super.initState();
    _controller = sheetScrollController(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    for (final controller in _folderControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changeFolder(ProxyFolder folder) {
    if (folder == _folder) {
      return;
    }
    setState(() {
      _folderDirection = folder.index > _folder.index ? 1 : -1;
      _folder = folder;
    });
  }

  ScrollController _folderController(ProxyFolder folder) {
    return _folderControllers.putIfAbsent(
      folder,
      () => sheetScrollController(context),
    );
  }

  ScrollController get _activeController {
    final iconMode =
        ref.read(proxiesStyleSettingProvider).type == ProxiesType.icons;
    return iconMode ? _folderController(_folder) : _controller;
  }

  void _handleChange(String groupName) {
    _autoScrollToGroup(groupName);
    final unfolded = Set.of(ref.read(unfoldSetProvider))
      ..addOrRemove(groupName);
    ref.read(proxiesActionProvider.notifier).updateCurrentUnfoldSet(unfolded);
  }

  double _getGroupOffset(String groupName) {
    if (!_activeController.hasClients ||
        _activeController.position.maxScrollExtent == 0) {
      return 0;
    }
    final state = ref.read(proxiesListStateProvider);
    final rowExtent = getRowExtent(state.proxyCardType);
    final headerExtent = _headerHeight + _gap;
    return groupOffset(
      groups: _shownGroups.isEmpty ? widget.groups : _shownGroups,
      groupName: groupName,
      groupColumns: _groupColumns,
      extentOf: (group) {
        if (!state.currentUnfoldSet.contains(group.name)) {
          return headerExtent;
        }
        final rowCount = (group.all.length + _columns - 1) ~/ _columns;
        return headerExtent + _rowsExtent(rowCount, rowExtent);
      },
    );
  }

  void _autoScrollToGroup(String groupName) {
    if (!_activeController.hasClients) {
      return;
    }
    final pixels = _activeController.position.pixels;
    final offset = _getGroupOffset(groupName);
    scrollToMakeVisible(
      _activeController,
      containerHeight: max(
        _activeController.position.viewportDimension - context.contentTopPadding,
        0,
      ),
      pixels: pixels,
      start: offset,
      end: offset + _headerHeight,
    );
  }

  void _scrollToGroupSelected(Group group) {
    final rowOffset = selectedRowOffset(
      proxies: group.all,
      selectedProxyName: ref.read(selectedProxyNameProvider(group.name)),
      columns: _columns,
      rowExtent: getRowExtent(ref.read(proxiesListStateProvider).proxyCardType),
    );
    if (rowOffset == null) {
      return;
    }
    animateScrollTo(_activeController, _getGroupOffset(group.name) + rowOffset);
  }

  @override
  Widget build(BuildContext context) {
    final groups = widget.groups;
    final cardType = ref.watch(
      proxiesListStateProvider.select((state) => state.proxyCardType),
    );
    ref.watch(themeSettingProvider.select((state) => state.textScale));
    final viewMode = ref.watch(viewModeProvider);
    final proxiesLayout = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.layout),
    );
    final iconMode = ref.watch(
      proxiesStyleSettingProvider.select(
        (state) => state.type == ProxiesType.icons,
      ),
    );
    final iconStyle = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.iconStyle),
    );
    final unfoldSet = ref.watch(unfoldSetProvider);
    final allGroups = ref.watch(groupsProvider);
    final groupNames = {for (final group in allGroups) group.name};
    final folder = iconMode ? _folder : ProxyFolder.all;
    final shownGroups = filterGroupsByFolder(groups, folder, groupNames);
    final flatNodes = folder == ProxyFolder.leafNodes
        ? flatLeafNodes(groups: groups, groupNames: groupNames)
        : const <({Proxy proxy, Group group})>[];
    _shownGroups = shownGroups;
    final mobile = ViewScope.isMobileOf(context);
    // Pulling tests what the folder shows, as the tab style tests its group;
    // the flat node folder tests the groups its nodes belong to.
    final refreshGroups = folder == ProxyFolder.leafNodes
        ? {
            for (final entry in flatNodes) entry.group.name: entry.group,
          }.values.toList()
        : shownGroups;
    final refreshBusy = ref.watch(
      delayTestingGroupsProvider.select(
        (busy) => refreshGroups.any((group) => busy.contains(group.name)),
      ),
    );
    final folderCounts = (
      all: groups.length,
      strategy: groups
          .where((group) => !groupIsNodeOnly(group, groupNames))
          .length,
      nodes: groups.where((group) => groupIsNodeOnly(group, groupNames)).length,
      leafNodes: countLeafNodes(groups: groups, groupNames: groupNames),
    );
    return WidthBuilder(
      builder: (_, maxWidth) {
        final gap = cardSpacingOf(context, viewMode);
        final margin = context.listInsets.margin;
        final width = max(maxWidth - margin * 2, 0.0);
        final groupColumns = iconMode
            ? 2
            : getGroupColumns(viewMode, width, gap);
        final groupWidth = (width - gap * (groupColumns - 1)) / groupColumns;
        final columns = getProxiesColumns(
          max(groupWidth - _headerInset * 2, 0),
          proxiesLayout,
        );
        final fullColumns = getProxiesColumns(
          max(width - _headerInset * 2, 0),
          proxiesLayout,
        );
        final headerHeight = iconMode
            ? groupIconCardHeightOf(cardType, iconStyle)
            : listHeaderHeight;
        _columns = columns;
        _groupColumns = groupColumns;
        _gap = gap;
        _headerHeight = headerHeight;
        Widget buildGroup(Group group, {bool fullWidth = false}) =>
            _GroupSliver(
              key: _GroupSliverKey(group.name),
              group: group,
              columns: fullWidth ? fullColumns : columns,
              cardType: cardType,
              gap: gap,
              iconMode: iconMode,
              headerHeight: headerHeight,
              iconStyle: iconStyle,
              onChange: _handleChange,
              onScrollToSelected: _scrollToGroupSelected,
            );
        // Card style pairs folded groups two to a row; an unfolded group
        // takes the full width so its nodes get the whole grid.
        List<Widget> buildIconSegments() {
          final slivers = <Widget>[];
          var folded = <Group>[];
          void flushFolded() {
            if (folded.isEmpty) {
              return;
            }
            final pair = folded;
            folded = [];
            slivers.add(
              pair.length == 1
                  ? SliverCrossAxisGroup(
                      slivers: [
                        SliverCrossAxisExpanded(
                          flex: 1,
                          sliver: SliverMainAxisGroup(
                            slivers: [buildGroup(pair.single)],
                          ),
                        ),
                        SliverConstrainedCrossAxis(
                          maxExtent: gap,
                          sliver: const SliverToBoxAdapter(),
                        ),
                        const SliverCrossAxisExpanded(
                          flex: 1,
                          sliver: SliverToBoxAdapter(),
                        ),
                      ],
                    )
                  : SliverCrossAxisGroup(
                      slivers: [
                        SliverCrossAxisExpanded(
                          flex: 1,
                          sliver: SliverMainAxisGroup(
                            slivers: [buildGroup(pair[0])],
                          ),
                        ),
                        SliverConstrainedCrossAxis(
                          maxExtent: gap,
                          sliver: const SliverToBoxAdapter(),
                        ),
                        SliverCrossAxisExpanded(
                          flex: 1,
                          sliver: SliverMainAxisGroup(
                            slivers: [buildGroup(pair[1])],
                          ),
                        ),
                      ],
                    ),
            );
          }

          for (final group in shownGroups) {
            if (unfoldSet.contains(group.name)) {
              flushFolded();
              slivers.add(buildGroup(group, fullWidth: true));
            } else {
              folded.add(group);
              if (folded.length == 2) {
                flushFolded();
              }
            }
          }
          flushFolded();
          return slivers;
        }
        Widget buildFlatNodes() => SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _flatNodeColumns,
              crossAxisSpacing: 8,
              mainAxisSpacing: proxyGridSpacing,
              mainAxisExtent: getItemHeight(cardType),
            ),
            itemCount: flatNodes.length,
            itemBuilder: (_, index) {
              final entry = flatNodes[index];
              return ProxyCard(
                testUrl: entry.group.testUrl,
                type: cardType,
                groupType: entry.group.type,
                key: ValueKey('flat.${entry.proxy.name}'),
                proxy: entry.proxy,
                groupName: entry.group.name,
              );
            },
          ),
        );
        Widget buildList({
          required List<Widget> slivers,
          ScrollController? controller,
          Key? key,
        }) => ArrivalCacheExtentBuilder(
              builder: (cacheExtent) => CustomScrollView(
                key: key ?? proxiesListStoreKey,
                controller: controller ?? _controller,
                scrollCacheExtent: cacheExtent,
                slivers: slivers,
              ),
            );
        if (iconMode) {
          final folderController = _folderController(folder);
          return Column(
            children: [
              ColoredBox(
                color: context.surfaceLevel.colorOf(context.colorScheme),
                child: SizedBox(height: context.contentTopPadding),
              ),
              SizedBox(
                height: _folderBarHeight + gap,
                child: _FolderBar(
                  folder: _folder,
                  counts: folderCounts,
                  onChange: _changeFolder,
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: context.motionDuration(commonDuration),
                  switchInCurve: Curves.ease,
                  switchOutCurve: Curves.ease,
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    alignment: Alignment.topCenter,
                    children: [...previousChildren, ?currentChild],
                  ),
                  transitionBuilder: (child, animation) {
                    final isCurrent = child.key == ValueKey(folder);
                    final begin = Offset(
                      (isCurrent ? _folderDirection : -_folderDirection)
                          .toDouble(),
                      0,
                    );
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: begin,
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    );
                  },
                  child: Scrollbar(
                    key: ValueKey(folder),
                    controller: folderController,
                    thumbVisibility: true,
                    child: ArrivalCacheExtentBuilder(
                      builder: (cacheExtent) => RefreshScrollView(
                        glyph: AppGlyphs.bolt,
                        label: context.appLocalizations.delayTest,
                        refreshingLabel:
                            context.appLocalizations.testingDelay,
                        refreshing: mobile && refreshBusy,
                        onRefresh: mobile
                            ? () {
                                Haptics.selectionClick();
                                return ref
                                    .read(proxiesActionProvider.notifier)
                                    .delayTestGroups(refreshGroups);
                              }
                            : null,
                        semanticChildCount: folder == ProxyFolder.leafNodes
                            ? flatNodes.length
                            : shownGroups.length,
                        key: ValueKey('folder.${folder.name}'),
                        controller: folderController,
                        scrollCacheExtent: cacheExtent,
                        padding: EdgeInsets.zero,
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            if (folder == ProxyFolder.leafNodes)
                              buildFlatNodes()
                            else
                              SliverPadding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: margin,
                                ),
                                sliver: SliverMainAxisGroup(
                                  slivers: buildIconSegments(),
                                ),
                              ),
                            SliverToBoxAdapter(
                              child: SizedBox(
                                height: 16 + context.bottomInset,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        return Scrollbar(
          controller: _controller,
          thumbVisibility: true,
          child: buildList(
            slivers: [
              PinnedHeaderSliver(
                child: iconMode
                    ? ColoredBox(
                        color: context.surfaceLevel.colorOf(
                          context.colorScheme,
                        ),
                        child: SizedBox(height: context.contentTopPadding),
                      )
                    : SizedBox(height: context.contentTopPadding),
              ),
              if (iconMode)
                PinnedHeaderSliver(
                  child: SizedBox(
                    height: _folderBarHeight + gap,
                    child: _FolderBar(
                      folder: _folder,
                      counts: folderCounts,
                      onChange: (folder) => setState(() => _folder = folder),
                    ),
                  ),
                ),
              if (folder == ProxyFolder.leafNodes)
                buildFlatNodes()
              else
                SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                sliver: iconMode
                    ? SliverMainAxisGroup(slivers: buildIconSegments())
                    : groupColumns == 1
                    ? SliverMainAxisGroup(
                        slivers: shownGroups
                            .map((group) => buildGroup(group))
                            .toList(),
                      )
                    : SliverCrossAxisGroup(
                        slivers: [
                          for (
                            var column = 0;
                            column < groupColumns;
                            column++
                          ) ...[
                            if (column > 0)
                              SliverConstrainedCrossAxis(
                                maxExtent: gap,
                                sliver: const SliverToBoxAdapter(),
                              ),
                            SliverCrossAxisExpanded(
                              flex: 1,
                              sliver: SliverMainAxisGroup(
                                slivers: [
                                  for (
                                    var index = column;
                                    index < shownGroups.length;
                                    index += groupColumns
                                  )
                                    buildGroup(shownGroups[index]),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(height: 16 + context.bottomInset),
              ),
            ],
          ),
        );
      },
    );
  }
}

double _rowsExtent(int rowCount, double rowExtent) =>
    rowCount == 0 ? 0 : rowCount * rowExtent + _lastRowGrowth;

class _GroupSliverKey extends ValueKey<String> {
  const _GroupSliverKey(super.value);
}

/// Watches only its own group's fold state, so folding one group leaves the
/// cards of every other group untouched, and keeps its rows sliver while the
/// inputs that shape it are equal.
class _GroupSliver extends ConsumerStatefulWidget {
  const _GroupSliver({
    super.key,
    required this.group,
    required this.columns,
    required this.cardType,
    required this.gap,
    required this.iconMode,
    required this.headerHeight,
    required this.iconStyle,
    required this.onChange,
    required this.onScrollToSelected,
  });

  final Group group;
  final int columns;
  final ProxyCardType cardType;
  final double gap;
  final bool iconMode;
  final double headerHeight;
  final ProxiesIconStyle iconStyle;
  final void Function(String groupName) onChange;
  final ValueChanged<Group> onScrollToSelected;

  @override
  ConsumerState<_GroupSliver> createState() => _GroupSliverState();
}

class _GroupSliverState extends ConsumerState<_GroupSliver>
    with SingleTickerProviderStateMixin {
  Widget? _rows;
  (double, double)? _rowsShape;
  double _rowExtent = 0;
  late final _controller = AnimationController(
    vsync: this,
    value: ref.read(unfoldSetProvider).contains(widget.group.name) ? 1 : 0,
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((_) => setState(() {}));
    ref.listenManual(
      unfoldSetProvider.select((state) => state.contains(widget.group.name)),
      (_, isExpand) => _handleUnfold(isExpand),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleUnfold(bool isExpand) {
    UnfoldMotion.run(
      _controller,
      open: isExpand,
      animate: !context.disableAnimations,
    );
  }

  @override
  void didUpdateWidget(_GroupSliver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.group != oldWidget.group ||
        widget.columns != oldWidget.columns ||
        widget.cardType != oldWidget.cardType ||
        widget.iconMode != oldWidget.iconMode) {
      _rows = null;
    }
  }

  Widget _buildCard(Proxy proxy) {
    final group = widget.group;
    final cardType = widget.cardType;
    return MemoBuilder(
      inputs: [proxy, group.name, group.type, group.testUrl, cardType],
      builder: (context) => SurfaceScope(
        level: context.raisedSurfaceLevel,
        child: Padding(
          padding: const EdgeInsets.only(bottom: proxyGridSpacing),
          child: ProxyCard(
            key: ValueKey('${group.name}.${proxy.name}'),
            testUrl: group.testUrl,
            type: cardType,
            groupType: group.type,
            proxy: proxy,
            groupName: group.name,
          ),
        ),
      ),
    );
  }

  /// Rows past the [count] the unfolding shows stay hidden until it settles,
  /// and build one after another behind the ones it shows.
  Widget _buildRows(double extent, double unfoldingExtent, int count) {
    final proxies = widget.group.all;
    final columns = widget.columns;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: _headerInset),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 8,
          mainAxisExtent: extent,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final row = index ~/ columns;
            final proxy = proxies[index];
            return UnfoldRow(
              key: ValueKey(proxy.name),
              motion: _controller,
              buildAfter: row < count
                  ? max(0.0, 1 - (row + 1) * extent / unfoldingExtent)
                  : min(0.6 + 0.1 * (row - count), 0.95),
              builder: (_) => _buildCard(proxy),
            );
          },
          childCount: proxies.length,
          addAutomaticKeepAlives: false,
          findChildIndexCallback: proxyIndexFinder(proxies),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groupName = widget.group.name;
    final isExpand = ref.watch(
      unfoldSetProvider.select((state) => state.contains(groupName)),
    );
    final unfolded = _controller.isCompleted;
    Widget? rows;
    if (!_controller.isDismissed && widget.group.all.isNotEmpty) {
      final extent = getRowExtent(widget.cardType);
      final columns = widget.columns;
      final rowCount = (widget.group.all.length + columns - 1) ~/ columns;
      final visible = min(
        rowCount.toDouble(),
        MediaQuery.sizeOf(context).height / extent,
      );
      final count = min(rowCount, visible.floor() + 1);
      final unfoldingExtent =
          count * extent + (count == rowCount ? _lastRowGrowth : 0);
      if (_rows == null || _rowsShape != (extent, unfoldingExtent)) {
        _rows = _buildRows(extent, unfoldingExtent, count);
        _rowsShape = (extent, unfoldingExtent);
      }
      if (unfolded) {
        _rowExtent = extent;
      }
      rows = UnfoldSliver(
        motion: _controller,
        unfoldingExtent: unfoldingExtent,
        reach: AppCorner.xl.ap(context),
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(context.colorScheme),
          shape: AppShape.vertical(
            top: AppCorner.none,
            bottom: AppCorner.xl.ap(context),
          ),
        ),
        sliver: SliverMainAxisGroup(
          slivers: [
            _rows!,
            const SliverToBoxAdapter(child: SizedBox(height: _lastRowGrowth)),
          ],
        ),
      );
    } else {
      _rows = null;
    }
    Widget buildHeader({double floating = 0, double lift = 0}) => SizedBox(
      height: widget.headerHeight,
      child: widget.iconMode
          ? GroupIconCard(
              key: ValueKey(groupName),
              group: widget.group,
              cardType: widget.cardType,
              iconStyle: widget.iconStyle,
              unfolded: unfolded,
              floating: floating,
              lift: lift,
              onChange: () => widget.onChange(groupName),
              onDelayTest: () {
                ref
                    .read(proxiesActionProvider.notifier)
                    .delayTestPageGroup(groupName);
              },
            )
          : ListHeader(
              enterAnimated: false,
              floating: floating,
              lift: lift,
              onScrollToSelected: widget.onScrollToSelected,
              key: ValueKey(groupName),
              isExpand: isExpand,
              unfolded: unfolded,
              unfold: _controller,
              group: widget.group,
              onChange: widget.onChange,
            ),
    );
    return _buildGroup(isExpand, buildHeader, rows);
  }

  /// The cover keeps scrolled rows from showing around the pinned top corners.
  Widget _buildGroup(
    bool isExpand,
    Widget Function({double floating, double lift}) buildHeader,
    Widget? rows,
  ) {
    double fraction(double distance) =>
        (distance / _liftDistance).clamp(0.0, 1.0);
    Widget withHeader(Widget child) => SliverPadding(
      padding: EdgeInsets.only(bottom: widget.gap),
      sliver: SliverMainAxisGroup(
        slivers: [
          PinnedHeaderSliver(child: child),
          ?rows,
        ],
      ),
    );
    final columns = widget.columns;
    final rowCount = (widget.group.all.length + columns - 1) ~/ columns;
    final rowsExtent = isExpand ? _rowsExtent(rowCount, _rowExtent) : 0.0;
    final coversRows = !_controller.isDismissed;
    final groupExtent =
        widget.headerHeight +
        (coversRows ? _rowsExtent(rowCount, getRowExtent(widget.cardType)) : 0);
    (double, double, double, Color)? headerState;
    Widget? group;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final beyondCache =
            constraints.remainingCacheExtent <= 0 ||
            constraints.scrollOffset + constraints.cacheOrigin >= groupExtent;
        final under = isExpand
            ? constraints.scrollOffset + constraints.overlap
            : 0.0;
        final state = beyondCache
            ? null
            : (
                fraction(under),
                fraction(min(under, rowsExtent - under)),
                isExpand ? constraints.overlap : 0.0,
                context.surfaceLevel.colorOf(context.colorScheme),
              );
        if (group != null && state == headerState) {
          return group!;
        }
        headerState = state;
        if (state == null) {
          return group = coversRows
              ? withHeader(SizedBox(height: widget.headerHeight))
              : SliverPadding(
                  padding: EdgeInsets.only(bottom: groupExtent + widget.gap),
                );
        }
        final (floating, lift, cover, pageColor) = state;
        return group = withHeader(
          RepaintBoundary(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (coversRows)
                  Positioned(
                    top: -cover,
                    left: 0,
                    right: 0,
                    height: cover + widget.headerHeight / 2,
                    child: ColoredBox(color: pageColor),
                  ),
                buildHeader(floating: floating, lift: lift),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ListHeader extends ConsumerWidget {
  final Group group;

  final Function(String groupName) onChange;
  final ValueChanged<Group> onScrollToSelected;
  final bool isExpand;

  /// Whether the rows have settled under the header, squaring its bottom.
  final bool unfolded;

  final bool enterAnimated;

  /// How far the group's own rows have scrolled under the pinned header, as a
  /// fraction of the distance that rounds its bottom corners.
  final double floating;

  /// The shadow that lifts the header off the rows under it.
  final double lift;

  final Animation<double> unfold;

  const ListHeader({
    super.key,
    this.enterAnimated = true,
    this.floating = 0,
    this.lift = 0,
    required this.group,
    required this.onChange,
    required this.onScrollToSelected,
    required this.isExpand,
    required this.unfolded,
    required this.unfold,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupName = group.name;
    final isDelayTesting = ref.watch(
      delayTestingGroupsProvider.select((state) => state.contains(groupName)),
    );
    final colorScheme = context.colorScheme;
    final level = floating > 0
        ? SurfaceLevel.floatingOf(colorScheme)
        : context.raisedSurfaceLevel;
    final radius = AppCorner.xl.ap(context);
    final card = Card(
      enterActionsOnRight: true,
      enterAnimated: enterAnimated,
      key: key,
      radius: radius - _headerButtonInset,
      fill: const Color(0x00000000),
      child: Padding(
        padding: const EdgeInsets.all(_headerInset - _headerButtonInset),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                children: [
                  _GroupIcon(src: group.icon, name: groupName),
                  Flexible(child: _GroupSummary(groupName: groupName)),
                ],
              ),
            ),
            _GroupActions(
              isExpand: isExpand,
              unfold: unfold,
              isDelayTesting: isDelayTesting,
              groupType: group.type.name,
              onScrollToSelected: () => onScrollToSelected(group),
              onDelayTest: () {
                ref
                    .read(proxiesActionProvider.notifier)
                    .delayTestPageGroup(groupName);
              },
              onToggle: () {
                onChange(groupName);
              },
            ),
          ],
        ),
      ),
      onPressed: () {
        onChange(groupName);
      },
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: level.colorOf(colorScheme),
        shape: AppShape.vertical(
          top: radius,
          bottom: unfolded ? radius * floating : radius,
        ),
        shadows: lift == 0 ? null : _floatingShadows(colorScheme, lift),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_headerButtonInset),
        child: SurfaceScope(
          // Card fills one level above its scope.
          level: SurfaceLevel.values[level.index - 1],
          child: card,
        ),
      ),
    );
  }
}

List<BoxShadow> _floatingShadows(ColorScheme colorScheme, double lift) {
  final strength = colorScheme.brightness == Brightness.dark ? 3.0 : 1.0;
  return [
    BoxShadow(
      color: colorScheme.shadow.withValues(alpha: 0.08 * strength * lift),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: colorScheme.shadow.withValues(alpha: 0.04 * strength * lift),
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
  ];
}

class _GroupIcon extends ConsumerWidget {
  const _GroupIcon({required this.src, required this.name});

  final String src;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconStyle = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.iconStyle),
    );
    return switch (iconStyle) {
      ProxiesIconStyle.filled => LayoutBuilder(
        builder: (_, constraints) {
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                height: constraints.maxHeight,
                width: constraints.maxWidth,
                alignment: Alignment.center,
                padding: EdgeInsets.all(6.ap(context)),
                decoration: ShapeDecoration(
                  color: context.raisedSurfaceLevel.colorOf(
                    context.colorScheme,
                  ),
                  shape: AppShape.all(AppCorner.xl.ap(context) - _headerInset),
                ),
                clipBehavior: Clip.antiAlias,
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: constraints.maxHeight - 12.ap(context),
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  child: CommonTargetIcon(
                    src: src,
                    fallback: GroupMonogram(name),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      ProxiesIconStyle.plain => Container(
        margin: const EdgeInsets.only(left: 2, right: 10),
        child: LayoutBuilder(
          builder: (_, constraints) {
            return IconTheme.merge(
              data: IconThemeData(
                size: constraints.maxHeight,
                color: context.colorScheme.primary,
              ),
              child: CommonTargetIcon(src: src, fallback: GroupMonogram(name)),
            );
          },
        ),
      ),
      // Lines the title up with the proxy card names below, which sit at the
      // row inset plus the card padding.
      ProxiesIconStyle.hidden => const SizedBox(width: 4),
    };
  }
}

class _GroupSummary extends StatelessWidget {
  const _GroupSummary({required this.groupName});

  final String groupName;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EmojiText(
          groupName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.callout.of(context, emphasized: true),
        ),
        const SizedBox(height: 2),
        Flexible(flex: 1, child: _SelectedProxyName(groupName: groupName)),
      ],
    );
  }
}

class _SelectedProxyName extends ConsumerWidget {
  const _SelectedProxyName({required this.groupName});

  final String groupName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proxyName = ref
        .watch(selectedProxyNameProvider(groupName))
        .takeFirstValid([]);
    if (proxyName.isEmpty) {
      return const SizedBox.shrink();
    }
    return EmojiText(
      proxyName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyle.caption1.of(context, emphasized: true).toLight,
    );
  }
}

class _GroupActions extends StatelessWidget {
  const _GroupActions({
    required this.isExpand,
    required this.unfold,
    required this.isDelayTesting,
    required this.groupType,
    required this.onScrollToSelected,
    required this.onDelayTest,
    required this.onToggle,
  });

  final bool isExpand;
  final Animation<double> unfold;
  final bool isDelayTesting;
  final String groupType;
  final VoidCallback onScrollToSelected;
  final VoidCallback onDelayTest;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return TonalButtonTheme(
      size: TonalButtonSize.compact,
      child: Row(
        children: [
          if (isExpand)
            TonalButtonGroup(
              size: TonalButtonSize.compact,
              children: [
                IconButton(
                  tooltip: context.appLocalizations.scrollToSelected,
                  onPressed: onScrollToSelected,
                  iconSize: 19,
                  icon: const GlyphIcon(AppGlyphs.locate),
                ),
                IconButton(
                  tooltip: context.appLocalizations.delayTest,
                  onPressed: isDelayTesting ? null : onDelayTest,
                  icon: isDelayTesting
                      ? const ActivityIndicator(size: 24)
                      : const GlyphIcon(AppGlyphs.bolt),
                ),
              ],
            )
          else
            Text(
              groupType,
              style: AppTextStyle.caption1
                  .of(context, emphasized: true)
                  .toLight,
            ),
          const SizedBox(width: 6),
          ElasticPress(
            child: IconButton(
              tooltip: isExpand
                  ? context.appLocalizations.showLess
                  : context.appLocalizations.showMore,
              onPressed: onToggle,
              icon: RotationTransition(
                turns: unfold.drive(UnfoldMotion.chevronTurns),
                child: const GlyphIcon(Glyphs.caretDown, fill: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FolderBar extends StatelessWidget {
  const _FolderBar({
    required this.folder,
    required this.counts,
    required this.onChange,
  });

  final ProxyFolder folder;
  final ({int all, int strategy, int nodes, int leafNodes}) counts;
  final ValueChanged<ProxyFolder> onChange;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return ColoredBox(
      color: context.surfaceLevel.colorOf(context.colorScheme),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: _folderBarHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      child: Row(
                        children: [
                          Expanded(
                            child: _FolderPill(
                              label: appLocalizations.proxyFolderAll,
                              count: counts.all,
                              glyph: AppGlyphs.dashboard,
                              selected: folder == ProxyFolder.all,
                              onTap: () => onChange(ProxyFolder.all),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _FolderPill(
                              label: appLocalizations.proxyFolderStrategy,
                              count: counts.strategy,
                              glyph: AppGlyphs.layers,
                              selected: folder == ProxyFolder.strategy,
                              onTap: () => onChange(ProxyFolder.strategy),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _FolderPill(
                              label: appLocalizations.proxyFolderNodes,
                              count: counts.nodes,
                              glyph: AppGlyphs.nodeGroup,
                              selected: folder == ProxyFolder.nodes,
                              onTap: () => onChange(ProxyFolder.nodes),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _FolderPill(
                              label: appLocalizations.proxyFolderLeafNodes,
                              count: counts.leafNodes,
                              glyph: AppGlyphs.devices,
                              selected: folder == ProxyFolder.leafNodes,
                              onTap: () => onChange(ProxyFolder.leafNodes),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _FolderPill extends StatelessWidget {
  const _FolderPill({
    required this.label,
    required this.count,
    required this.glyph,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Glyph glyph;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Card(
      isSelected: selected,
      fillsSelection: true,
      shape: AppShape.full,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      onPressed: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GlyphIcon(glyph, size: _folderPillIconSize),
          const SizedBox(width: _folderPillIconGap),
          Flexible(
            child: AnimatedDefaultTextStyle(
              duration: midDuration,
              style: AppTextStyle.caption1
                  .of(context, emphasized: true)
                  .copyWith(
                    color: selected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurfaceVariant,
                  ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: _folderPillCountGap),
          AnimatedDefaultTextStyle(
            duration: midDuration,
            style: AppTextStyle.caption1
                .of(context)
                .copyWith(
                  color: selected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurfaceVariant,
                ),
            child: Text('$count'),
          ),
        ],
      ),
    );
  }
}
