import 'dart:math';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'card.dart';
import 'common.dart';
import 'group_actions.dart';
import 'icon_card.dart';
import 'landing_dialog.dart';
import 'path_mark.dart';
import 'unfold.dart';

const _headerInset = 10.0;
const _headerButtonInset = 4.0;
const _lastRowGrowth = _headerInset - proxyGridSpacing;
const _folderBarHeight = 40.0;
const _folderPillIconGap = 2.0;
const _folderPillCountGap = 1.0;
const _folderPillIconSize = 14.0;
const _flatNodeColumns = 2;
const _folderSwipeDistance = 56.0;
const _folderSwipeVelocity = 300.0;

class ProxiesListView extends LiveConsumerWidget {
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

class _GroupListState extends ConsumerState<_GroupList>
    with SingleTickerProviderStateMixin {
  // One controller per switch key: the outgoing list keeps its own while
  // the incoming one slides over it, as in the formal build.
  final Map<Object, ScrollController> _controllers = {};
  Object _switchKey = ProxyFolder.all;
  Object? _previousSwitchKey;
  ProxyFolder? _incomingFolder;
  int _incomingDirection = 1;
  double _pageWidth = 0;
  bool _settling = false;
  bool _suppressSwitch = false;
  int _swipeToken = 0;
  int _columns = 1;
  int _fullColumns = 1;
  int _groupColumns = 1;
  double _gap = 0;
  double _headerHeight = 0;
  bool _iconMode = false;
  List<Group> _shownGroups = const [];
  ProxyFolder _folder = ProxyFolder.all;
  final _swipeOffset = ValueNotifier<double>(0);
  late final _swipeController = AnimationController(
    vsync: this,
    duration: commonDuration,
  )..addListener(() => _swipeOffset.value = _swipeAnimation?.value ?? 0);
  Animation<double>? _swipeAnimation;
  double _swipeBase = 0;
  double _swipeDistance = 0;

  ScrollController get _controller => _controllers.putIfAbsent(
    _switchKey,
    () => sheetScrollController(context),
  );

  ScrollController _controllerFor(Object key, {double initialOffset = 0}) =>
      _controllers.putIfAbsent(
        key,
        () => sheetScrollController(
          context,
          initialScrollOffset: initialOffset,
        ),
      );

  double get _width =>
      _pageWidth > 0 ? _pageWidth : MediaQuery.sizeOf(context).width;

  // A folder pill tap slides the target in beside the current page.
  void _changeFolder(ProxyFolder folder) {
    if (folder == _folder && _incomingFolder == null) {
      return;
    }
    _swipeToken++;
    _swipeController.stop();
    if (context.disableAnimations) {
      _swipeOffset.value = 0;
      setState(() {
        _folder = folder;
        _incomingFolder = null;
        _settling = false;
      });
      return;
    }
    _swipeOffset.value = 0;
    setState(() {
      _incomingFolder = folder;
      _incomingDirection = folder.index > _folder.index ? 1 : -1;
    });
    _animateSwipeTo(-_incomingDirection * _width, target: folder);
  }

  void _onFolderSwipeStart(DragStartDetails details) {
    _swipeToken++;
    _swipeController.stop();
    if (_settling) {
      setState(() => _settling = false);
    }
    _swipeBase = _swipeOffset.value;
    _swipeDistance = 0;
  }

  void _onFolderSwipeUpdate(DragUpdateDetails details) {
    _swipeDistance += details.delta.dx;
    final raw = _swipeBase + _swipeDistance;
    final direction = raw < 0 ? 1 : -1;
    final neighborIndex = _folder.index + direction;
    final hasNeighbor =
        raw != 0 &&
        neighborIndex >= 0 &&
        neighborIndex < ProxyFolder.values.length;
    final incoming = hasNeighbor ? ProxyFolder.values[neighborIndex] : null;
    if (incoming != _incomingFolder ||
        (incoming != null && direction != _incomingDirection)) {
      setState(() {
        _incomingFolder = incoming;
        _incomingDirection = direction;
      });
    }
    final width = _width;
    _swipeOffset.value = max(
      -width,
      min(width, hasNeighbor ? raw : raw * 0.35),
    );
  }

  void _onFolderSwipeEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final offset = _swipeOffset.value;
    final step = offset.abs() >= _width / 2
        ? (offset < 0 ? 1 : -1)
        : velocity.abs() >= _folderSwipeVelocity
        ? (velocity < 0 ? 1 : -1)
        : offset.abs() >= _folderSwipeDistance
        ? (offset < 0 ? 1 : -1)
        : 0;
    _settleFolderSwipe(step);
  }

  void _settleFolderSwipe(int step) {
    final index = _folder.index + step;
    final target =
        step != 0 && index >= 0 && index < ProxyFolder.values.length
        ? ProxyFolder.values[index]
        : null;
    if (target == null) {
      _animateSwipeTo(0);
      return;
    }
    if (_incomingFolder != target) {
      setState(() {
        _incomingFolder = target;
        _incomingDirection = step;
      });
    }
    _animateSwipeTo(-step * _width, target: target);
  }

  // The settle carries the pair the rest of the width, then swaps.
  void _animateSwipeTo(double end, {ProxyFolder? target}) {
    final begin = _swipeOffset.value;
    if (context.disableAnimations || begin == end) {
      _finishSwipe(target);
      return;
    }
    final token = ++_swipeToken;
    setState(() => _settling = true);
    _swipeAnimation = Tween<double>(begin: begin, end: end).animate(
      CurvedAnimation(parent: _swipeController, curve: Curves.easeOutCubic),
    );
    _swipeController.duration = context.motionDuration(commonDuration);
    _swipeController.forward(from: 0).whenComplete(() {
      if (mounted && token == _swipeToken) {
        _finishSwipe(target);
      }
    });
  }

  void _finishSwipe(ProxyFolder? target) {
    _swipeOffset.value = 0;
    if (target == null || target == _folder) {
      setState(() {
        _incomingFolder = null;
        _settling = false;
      });
      return;
    }
    // The slide already brought the target in; the switcher must not slide
    // it a second time as the folder state catches up.
    _suppressSwitch = true;
    setState(() {
      _folder = target;
      _incomingFolder = null;
      _settling = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _suppressSwitch) {
        setState(() => _suppressSwitch = false);
      }
    });
  }

  @override
  void dispose() {
    _swipeController.dispose();
    _swipeOffset.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _handleChange(String groupName) {
    if (!_iconMode) {
      _autoScrollToGroup(groupName);
      _toggleGroup(groupName);
      return;
    }
    // Re-pairing moves the toggled top by a row; measure after layout.
    final pixels = _controller.hasClients ? _controller.position.pixels : null;
    _toggleGroup(groupName);
    if (pixels == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _autoScrollToGroup(groupName, pixels: pixels);
      }
    });
  }

  void _toggleGroup(String groupName) {
    final unfolded = Set.of(ref.read(unfoldSetProvider))
      ..addOrRemove(groupName);
    ref.read(proxiesActionProvider.notifier).updateCurrentUnfoldSet(unfolded);
  }

  double _getGroupOffset(String groupName) {
    if (!_controller.hasClients || _controller.position.maxScrollExtent == 0) {
      return 0;
    }
    final state = ref.read(proxiesListStateProvider);
    final rowExtent = getRowExtent(state.proxyCardType);
    final headerExtent = _headerHeight + _gap;
    // Measure the groups actually shown (folder filter applied), not all.
    final shown = _shownGroups.any((group) => group.name == groupName)
        ? _shownGroups
        : widget.groups;
    double unfoldedExtent(Group group, int columns) {
      final rowCount = (group.all.length + columns - 1) ~/ columns;
      return headerExtent + _rowsExtent(rowCount, rowExtent);
    }

    if (_iconMode) {
      return iconGroupOffset(
        groups: shown,
        groupName: groupName,
        isUnfolded: (group) => state.currentUnfoldSet.contains(group.name),
        foldedExtent: headerExtent,
        unfoldedExtentOf: (group) => unfoldedExtent(group, _fullColumns),
      );
    }
    return groupOffset(
      groups: shown,
      groupName: groupName,
      groupColumns: _groupColumns,
      extentOf: (group) => state.currentUnfoldSet.contains(group.name)
          ? unfoldedExtent(group, _columns)
          : headerExtent,
    );
  }

  void _autoScrollToGroup(String groupName, {double? pixels}) {
    if (!_controller.hasClients) {
      return;
    }
    final offset = _getGroupOffset(groupName);
    scrollToMakeVisible(
      _controller,
      // The top inset and folder bar sit outside the scroll view now, so
      // the viewport already is the visible height.
      containerHeight: _controller.position.viewportDimension,
      pixels: pixels ?? _controller.position.pixels,
      start: offset,
      end: offset + _headerHeight,
    );
  }

  void _scrollToGroupSelected(Group group) {
    final rowOffset = selectedRowOffset(
      proxies: group.all,
      selectedProxyName: ref.read(selectedProxyNameProvider(group.name)),
      columns: _iconMode ? _fullColumns : _columns,
      rowExtent: getRowExtent(ref.read(proxiesListStateProvider).proxyCardType),
    );
    if (rowOffset == null) {
      return;
    }
    animateScrollTo(_controller, _getGroupOffset(group.name) + rowOffset);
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
    final sortType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.sortType),
    );
    final DelayMap delayMap = sortType == ProxiesSortType.delay
        ? ref.watch(delaysAtLastTestBatchProvider)
        : const {};
    final defaultTestUrl = ref.watch(realTestUrlProvider());
    final mobile = ViewScope.isMobileOf(context);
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
        final gridWidth = max(groupWidth - _headerInset * 2, 0.0);
        final columns = getProxiesColumns(gridWidth, proxiesLayout);
        final fullGridWidth = max(width - _headerInset * 2, 0.0);
        final fullColumns = getProxiesColumns(fullGridWidth, proxiesLayout);
        final headerHeight = iconMode
            ? groupIconCardHeightOf(cardType, iconStyle)
            : listHeaderHeight;
        _columns = columns;
        _fullColumns = fullColumns;
        _groupColumns = groupColumns;
        _gap = gap;
        _headerHeight = headerHeight;
        _iconMode = iconMode;
        _shownGroups = shownGroups;
        Widget buildGroup(Group group, {bool fullWidth = false}) {
          final groupColumnsCount = fullWidth ? fullColumns : columns;
          final fillsDelay = fillsProxyDelay(
            fullWidth ? fullGridWidth : gridWidth,
            groupColumnsCount,
          );
          return MemoBuilder(
            key: _GroupSliverKey(group.name),
            inputs: [
              group,
              groupColumnsCount,
              cardType,
              fillsDelay,
              gap,
              getRowExtent(cardType),
              headerHeight,
              iconMode,
              iconStyle,
              sortType,
            ],
            builder: (_) => _GroupSliver(
              group: group,
              columns: groupColumnsCount,
              cardType: cardType,
              fillsDelay: fillsDelay,
              gap: gap,
              iconMode: iconMode,
              headerHeight: headerHeight,
              iconStyle: iconStyle,
              sortType: sortType,
              onChange: _handleChange,
              onScrollToSelected: _scrollToGroupSelected,
            ),
          );
        }

        // Card style pairs folded groups two to a row; an unfolded group
        // takes the full width so its nodes get the whole grid.
        List<Widget> buildIconSegments(List<Group> pageGroups) {
          final slivers = <Widget>[];
          var folded = <Group>[];
          void flushFolded() {
            if (folded.isEmpty) {
              return;
            }
            final pair = folded;
            folded = [];
            slivers.add(
              SliverCrossAxisGroup(
                slivers: [
                  SliverCrossAxisExpanded(
                    flex: 1,
                    sliver: SliverMainAxisGroup(slivers: [buildGroup(pair[0])]),
                  ),
                  SliverConstrainedCrossAxis(
                    maxExtent: gap,
                    sliver: const SliverToBoxAdapter(),
                  ),
                  SliverCrossAxisExpanded(
                    flex: 1,
                    sliver: pair.length == 1
                        ? const SliverToBoxAdapter()
                        : SliverMainAxisGroup(slivers: [buildGroup(pair[1])]),
                  ),
                ],
              ),
            );
          }

          for (final group in pageGroups) {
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

        Widget buildFlatNodes(
          List<({Proxy proxy, Group group})> flatNodes,
        ) => SliverPadding(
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
                fillsDelay: true,
              );
            },
          ),
        );
        Widget buildList({
          required ProxyFolder pageFolder,
          required List<Group> pageGroups,
          required List<({Proxy proxy, Group group})> flatNodes,
          required List<Widget> slivers,
          required ScrollController controller,
        }) {
          // Pulling tests what the folder shows, as the tab style tests its
          // group; the flat node folder tests the groups its nodes belong to.
          final refreshGroups = pageFolder == ProxyFolder.leafNodes
              ? {
                  for (final entry in flatNodes) entry.group.name: entry.group,
                }.values.toList()
              : pageGroups;
          final refreshBusy = ref.watch(
            delayTestingGroupsProvider.select(
              (busy) => refreshGroups.any((group) => busy.contains(group.name)),
            ),
          );
          return ArrivalCacheExtentBuilder(
            builder: (cacheExtent) => RefreshScrollView(
              glyph: AppGlyphs.bolt,
              label: context.appLocalizations.delayTest,
              refreshingLabel: context.appLocalizations.testingDelay,
              refreshing: mobile && refreshBusy,
              bounces: mobile,
              onRefresh: mobile && ref.watch(coreHasConfigProvider)
                  ? () {
                      HapticFeedback.selectionClick();
                      final action = ref.read(proxiesActionProvider.notifier);
                      return Future.wait([
                        for (final group in refreshGroups)
                          action.delayTestPageGroup(
                            group.name,
                            matchSearch: false,
                          ),
                      ]);
                    }
                  : null,
              semanticChildCount: pageFolder == ProxyFolder.leafNodes
                  ? flatNodes.length
                  : pageGroups.length,
              key: iconMode
                  ? PageStorageKey('proxies_list.${pageFolder.name}')
                  : proxiesListStoreKey,
              controller: controller,
              scrollCacheExtent: cacheExtent,
              padding: EdgeInsets.zero,
              sliver: SliverMainAxisGroup(slivers: slivers),
            ),
          );
        }

        Widget buildPage(ProxyFolder pageFolder, {bool current = false}) {
          final pageGroups = current
              ? shownGroups
              : filterGroupsByFolder(groups, pageFolder, groupNames);
          final flatNodes = pageFolder == ProxyFolder.leafNodes
              ? sortFlatLeafNodes(
                  flatLeafNodes(groups: groups, groupNames: groupNames),
                  sortType: sortType,
                  delayMap: delayMap,
                  defaultTestUrl: defaultTestUrl,
                )
              : const <({Proxy proxy, Group group})>[];
          final pageKey = (iconMode, pageFolder, proxiesLayout, cardType);
          var initialOffset = 0.0;
          if (current && !_controllers.containsKey(pageKey)) {
            final previous = _previousSwitchKey;
            final previousController = previous == null
                ? null
                : _controllers[previous];
            // A layout or size switch keeps the place in the list, as the
            // tab style does; only the grid shape changes.
            if (previous is (bool, ProxyFolder, ProxiesLayout, ProxyCardType) &&
                previous.$1 == iconMode &&
                previous.$2 == pageFolder &&
                previousController != null &&
                previousController.hasClients) {
              initialOffset = previousController.position.pixels;
            }
          }
          final controller = _controllerFor(
            pageKey,
            initialOffset: initialOffset,
          );
          if (current) {
            _switchKey = pageKey;
            _previousSwitchKey = pageKey;
          }
          return Scrollbar(
            key: ValueKey(pageKey),
            controller: controller,
            thumbVisibility: true,
            child: buildList(
              pageFolder: pageFolder,
              pageGroups: pageGroups,
              flatNodes: flatNodes,
              controller: controller,
              slivers: [
                if (pageFolder == ProxyFolder.leafNodes)
                  buildFlatNodes(flatNodes)
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: margin),
                    sliver: iconMode
                        ? SliverMainAxisGroup(
                            slivers: buildIconSegments(pageGroups),
                          )
                        : groupColumns == 1
                        ? SliverMainAxisGroup(
                            slivers: pageGroups.map(buildGroup).toList(),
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
                                        index < pageGroups.length;
                                        index += groupColumns
                                      )
                                        buildGroup(pageGroups[index]),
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
        }

        _pageWidth = maxWidth;
        final incomingFolder = iconMode ? _incomingFolder : null;
        // The top inset and folder bar sit outside the scroll view, as in
        // the formal build; pinned inside it, a pull drags them down with
        // the refresh row and leaves a blank band above the cards. The
        // folder bar itself stays put while the pages slide under it.
        return Column(
          children: [
            SizedBox(height: context.contentTopPadding),
            if (iconMode)
              SizedBox(
                height: _folderBarHeight + gap,
                child: _FolderBar(
                  folder: _folder,
                  counts: folderCounts,
                  onChange: _changeFolder,
                ),
              ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragStart: iconMode ? _onFolderSwipeStart : null,
                onHorizontalDragUpdate: iconMode
                    ? _onFolderSwipeUpdate
                    : null,
                onHorizontalDragEnd: iconMode ? _onFolderSwipeEnd : null,
                onHorizontalDragCancel: iconMode
                    ? () => _settleFolderSwipe(0)
                    : null,
                child: Stack(
                  children: [
                    if (incomingFolder != null)
                      Positioned.fill(
                        child: ValueListenableBuilder<double>(
                          valueListenable: _swipeOffset,
                          builder: (_, offset, child) => Transform.translate(
                            offset: Offset(
                              offset + _incomingDirection * maxWidth,
                              0,
                            ),
                            child: child,
                          ),
                          child: IgnorePointer(
                            child: ExcludeSemantics(
                              child: buildPage(incomingFolder),
                            ),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      child: ValueListenableBuilder<double>(
                        valueListenable: _swipeOffset,
                        builder: (_, offset, child) => Transform.translate(
                          offset: Offset(offset, 0),
                          child: child,
                        ),
                        child: IgnorePointer(
                          ignoring: _settling,
                          // Folder changes slide in beside the page above;
                          // what reaches the switcher is a layout, size or
                          // style change, which cross-fades in place.
                          child: AnimatedSwitcher(
                            duration: _suppressSwitch
                                ? Duration.zero
                                : context.motionDuration(commonDuration),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeOutCubic,
                            layoutBuilder: (currentChild, previousChildren) =>
                                Stack(
                                  alignment: Alignment.topCenter,
                                  children: [
                                    ...previousChildren,
                                    ?currentChild,
                                  ],
                                ),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.98,
                                      end: 1,
                                    ).animate(animation),
                                    alignment: Alignment.topCenter,
                                    child: child,
                                  ),
                                ),
                            child: buildPage(folder, current: true),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
    required this.group,
    required this.columns,
    required this.cardType,
    required this.fillsDelay,
    required this.gap,
    required this.iconMode,
    required this.headerHeight,
    required this.iconStyle,
    required this.sortType,
    required this.onChange,
    required this.onScrollToSelected,
  });

  final Group group;
  final int columns;
  final ProxyCardType cardType;
  final bool fillsDelay;
  final double gap;
  final bool iconMode;
  final double headerHeight;
  final ProxiesIconStyle iconStyle;
  final ProxiesSortType sortType;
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
        widget.fillsDelay != oldWidget.fillsDelay ||
        widget.sortType != oldWidget.sortType ||
        widget.iconMode != oldWidget.iconMode) {
      _rows = null;
    }
  }

  Widget _buildCard(Proxy proxy) {
    final group = widget.group;
    final cardType = widget.cardType;
    final fillsDelay = widget.fillsDelay;
    return MemoBuilder(
      inputs: [
        proxy,
        group.name,
        group.type,
        group.testUrl,
        cardType,
        fillsDelay,
      ],
      builder: (context) => SurfaceScope(
        level: context.raisedSurfaceLevel,
        child: Padding(
          padding: const EdgeInsets.only(bottom: proxyGridSpacing),
          child: ProxyCard(
            key: ValueKey('${group.name}.${proxy.name}'),
            testUrl: group.testUrl,
            type: cardType,
            fillsDelay: fillsDelay,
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
          crossAxisSpacing: proxyGridSpacing,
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
              onDelayTest: ref.watch(coreHasConfigProvider)
                  ? () {
                      ref
                          .read(proxiesActionProvider.notifier)
                          .delayTestPageGroup(groupName);
                    }
                  : null,
            )
          : ListHeader(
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

  Widget _buildGroup(
    bool isExpand,
    Widget Function({double floating, double lift}) buildHeader,
    Widget? rows,
  ) {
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
    (double, double, double)? headerState;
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
                pinnedHeaderLift(under),
                pinnedHeaderLift(min(under, rowsExtent - under)),
                isExpand ? constraints.overlap : 0.0,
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
        final (floating, lift, cover) = state;
        return group = withHeader(
          RepaintBoundary(
            child: PinnedHeaderCover(
              above: cover,
              depth: coversRows ? widget.headerHeight / 2 : 0,
              child: buildHeader(floating: floating, lift: lift),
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

  /// How far the group's own rows have scrolled under the pinned header, as a
  /// fraction of the distance that rounds its bottom corners.
  final double floating;

  /// The shadow that lifts the header off the rows under it.
  final double lift;

  final Animation<double> unfold;

  const ListHeader({
    super.key,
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
    final status = ref.watch(ownPathStatusProvider(groupName, isGroup: true));
    final colorScheme = context.colorScheme;
    final level = floating > 0
        ? SurfaceLevel.floatingOf(colorScheme)
        : context.raisedSurfaceLevel;
    final radius = AppCorner.xl.ap(context);
    final card = Card(
      enterActionsOnRight: true,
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
            GroupActions(
              isExpand: isExpand,
              unfold: unfold,
              isDelayTesting: isDelayTesting,
              groupType: group.type.name,
              path: status == null
                  ? null
                  : _PathChip(group: group, status: status),
              onScrollToSelected: () => onScrollToSelected(group),
              onDelayTest: ref.watch(coreHasConfigProvider)
                  ? () {
                      ref
                          .read(proxiesActionProvider.notifier)
                          .delayTestPageGroup(groupName);
                    }
                  : null,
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
        shadows: lift == 0 ? null : pinnedHeaderShadows(colorScheme, lift),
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
            child: MarkWell(
              src: src,
              name: name,
              size: constraints.maxHeight,
              padding: 6.ap(context),
              shape: AppShape.all(AppCorner.xl.ap(context) - _headerInset),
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

class _PathChip extends StatelessWidget {
  const _PathChip({required this.group, required this.status});

  final Group group;
  final PathStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.colorOf(context.colorScheme);
    final label = status.labelOf(group.name, context.appLocalizations);
    return Tooltip(
      message: label,
      child: PressSurface(
        fill: color.withValues(alpha: 0.12),
        shape: AppShape.full,
        inkColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        tapTarget: PathMark.size,
        onPressed: () => showLandingDialog(group.name, isGroup: true),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            GlyphIcon(AppGlyphs.send, size: 14, fill: 1, color: color),
            Text(
              group.type.name,
              style: AppTextStyle.caption1
                  .of(context, emphasized: true)
                  .copyWith(color: color),
            ),
          ],
        ),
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
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: _folderBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
        ),
        const Spacer(),
      ],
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
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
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
