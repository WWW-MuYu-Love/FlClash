import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/host/app_host.dart';
import 'package:fl_clash/host/generated/host_api.dart';
import 'package:fl_clash/host/state_queries.dart';
import 'package:fl_clash/models/usage.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/usage_period.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/usage.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'usage_all.dart';
import 'usage_detail.dart';
import 'usage_summary.dart';
import 'usage_table.dart';

typedef _Shown = ({
  UsageRange range,
  int? selected,
  int from,
  int to,
  List<UsageSum> bars,
  List<(UsageDimension, UsageTop)> tops,
  List<UsageRuleHit> ruleHits,
  bool ruleHitsFailed,
});

void showUsageSheet(BuildContext context) {
  showNestedSheet<void>(context, builder: (_) => const UsageView());
}

void turnOnUsage(WidgetRef ref) {
  ref
      .read(appSettingProvider.notifier)
      .update((state) => state.copyWith(trafficStatistics: true));
}

class UsageView extends ConsumerStatefulWidget {
  const UsageView({super.key});

  @override
  ConsumerState<UsageView> createState() => _UsageViewState();
}

class _UsageViewState extends ConsumerState<UsageView>
    with WidgetsBindingObserver, ActivePollingMixin<UsageView> {
  static const _columnsFrom = 840.0;
  static const _periodsWidth = 300.0;

  late final ScrollController _controller;
  late var _period = ref.read(appSettingProvider).usagePeriod;
  var _offset = 0;
  var _today = currentDay();
  int? _selected;
  UsageDimension? _tab;
  _Shown? _shown;
  var _refreshing = false;

  @override
  Duration get pollInterval => const Duration(minutes: 1);

  // Only on showing the page: what starts the Core takes each minute after.
  @override
  void didStartPolling() {
    unawaited(ref.read(usageActionProvider.notifier).collect());
  }

  @override
  Future<void> poll(PollGuard isCurrent) async {
    final today = currentDay();
    if (today != _today) {
      setState(() {
        _today = today;
        _selected = null;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // No design library is imported to load these.
    unawaited(initializeDateFormatting());
    _controller = sheetScrollController(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleClear() async {
    final l = context.appLocalizations;
    final confirmed = await dialogs.showMessage(
      title: l.usageClear,
      message: TextSpan(text: l.usageClearConfirm),
      confirmText: l.delete,
      destructive: true,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      // Take what the Core still holds first, or it lands after the clear
      // and the records come back.
      await ref.read(usageActionProvider.notifier).collect();
      await host.client.usageClear();
    } catch (_) {
      if (mounted) {
        await dialogs.showAlert(
          title: l.usageClear,
          message: TextSpan(text: l.usageClearFailed),
        );
      }
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _offset = 0;
      _selected = null;
      _shown = null;
    });
    await dialogs.showAlert(
      title: l.usageClear,
      message: TextSpan(text: l.usageClearDone),
    );
  }

  Future<void> _handleRefresh() async {
    if (_refreshing) {
      return;
    }
    setState(() {
      _refreshing = true;
      _today = currentDay();
    });
    try {
      await ref.read(usageActionProvider.notifier).collect();
      if (!mounted) {
        return;
      }
      final range = UsageRange(_period, _offset, _today);
      final day = _period == UsagePeriod.day || _selected == null
          ? null
          : usageDay(range.dateOfBar(_selected!));
      final from = day ?? range.from;
      final to = day ?? range.to;
      final bars = usageBarsProvider(range);
      final ruleHits = usageRuleHitsProvider(from, to);
      final tops = [
        for (final dimension in ref.read(usageDimensionsProvider))
          usageTopProvider(dimension, from, to),
      ];
      ref.invalidate(bars);
      ref.invalidate(ruleHits);
      for (final top in tops) {
        ref.invalidate(top);
      }
      ref.invalidate(usageRecordedProvider);
      ref.invalidate(usageNamesProvider);
      ref.invalidate(usageTotalProvider);
      ref.invalidate(usageCountsProvider);
      await Future.wait([
        ref.read(bars.future),
        ref.read(ruleHits.future),
        for (final top in tops) ref.read(top.future),
      ]).timeout(const Duration(seconds: 15));
    } catch (_) {
      // The cards keep what they show; a failed read says so itself.
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  void _show(UsagePeriod period, int offset) {
    setState(() {
      _period = period;
      _offset = offset;
      _selected = null;
    });
  }

  /// The last period read in full, so a switch never empties the page.
  (_Shown?, bool failed) _read({required bool mobile}) {
    final range = UsageRange(_period, _offset, _today);
    // An hour has only its total stored, so the rankings stay on its day.
    final day = _period == UsagePeriod.day || _selected == null
        ? null
        : usageDay(range.dateOfBar(_selected!));
    final from = day ?? range.from;
    final to = day ?? range.to;
    final bars = ref.watch(usageBarsProvider(range));
    // The table layout never shows rule hits, so it must not read them.
    final ruleHits = mobile ? ref.watch(usageRuleHitsProvider(from, to)) : null;
    final tops = [
      if (mobile)
        for (final dimension in ref.watch(usageDimensionsProvider))
          (dimension, ref.watch(usageTopProvider(dimension, from, to))),
    ];
    // A rule-hits failure only empties its own card; the rest of the page
    // still reads, and the card offers its own retry.
    final ruleHitsFailed =
        ruleHits != null && ruleHits.hasError && !ruleHits.hasValue;
    if ([
      bars,
      for (final (_, top) in tops) top,
    ].any((read) => read.hasError && !read.hasValue)) {
      return (null, true);
    }
    if (bars.value case final bars?
        when tops.every((top) => top.$2.hasValue) &&
            (ruleHits == null || ruleHits.hasValue || ruleHitsFailed)) {
      _shown = (
        range: range,
        selected: _selected,
        from: from,
        to: to,
        bars: bars,
        tops: [
          for (final (dimension, top) in tops) (dimension, top.requireValue),
        ],
        ruleHits: ruleHits?.value ?? const [],
        ruleHitsFailed: ruleHitsFailed,
      );
    }
    return (_shown, false);
  }

  (String? note, String scope) _scopeOf(_Shown shown) {
    final _Shown(:range, :selected) = shown;
    final title = usageRangeTitle(context, range);
    if (selected == null) {
      return (null, title);
    }
    if (range.period == UsagePeriod.day) {
      final note = context.appLocalizations.usageAllDay(title);
      return (note, note);
    }
    return (null, usageBarName(context, range, selected));
  }

  List<Widget> _overview(
    _Shown shown, {
    required bool recording,
    required bool wide,
  }) {
    final l = context.appLocalizations;
    final _Shown(:range, :selected, :bars) = shown;
    final periods = SegmentedControl<UsagePeriod>(
      segments: [
        (UsagePeriod.day, l.usageDay),
        (UsagePeriod.week, l.usageWeek),
        (UsagePeriod.month, l.usageMonth),
      ],
      value: _period,
      onChanged: (period) {
        _show(period, 0);
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(usagePeriod: period));
      },
    );
    return [
      if (!recording) ...const [_OffNotice(), SizedBox(height: 12)],
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(width: _periodsWidth, child: periods),
        )
      else
        periods,
      const SizedBox(height: 12),
      UsageSummary(
        range: range,
        bars: bars,
        selected: selected,
        wide: wide,
        onSelect: (index) {
          if (range == UsageRange(_period, _offset, _today)) {
            setState(() => _selected = index);
          }
        },
        onOlder: () => _show(_period, _offset + 1),
        onNewer: _offset == 0 ? null : () => _show(_period, _offset - 1),
      ),
    ];
  }

  Widget _buildList(
    _Shown shown,
    List<Widget> overview,
    EdgeInsets padding,
    ScrollCacheExtent? cacheExtent,
  ) {
    final (note, scope) = _scopeOf(shown);
    return ListView(
      key: usageStoreKey,
      controller: _controller,
      scrollCacheExtent: cacheExtent,
      padding: padding,
      children: [
        ...overview,
        _RuleHits(
          hits: shown.ruleHits,
          failed: shown.ruleHitsFailed,
          onRetry: () => ref.invalidate(usageRuleHitsProvider),
          scope: scope,
          range: shown.range,
          from: shown.from,
          to: shown.to,
        ),
        if (shown.tops.isNotEmpty)
          _Rankings(
            tops: shown.tops,
            tab: _tab,
            // An hour's rankings are its whole day's, so their share is of
            // the day; a picked day of a week or month is its own scope.
            total:
                shown.selected == null || shown.range.period == UsagePeriod.day
                ? shown.bars.fold(0, (sum, bar) => sum + bar.total)
                : shown.bars[shown.selected!].total,
            note: note,
            scope: scope,
            range: shown.range,
            from: shown.from,
            to: shown.to,
            onTab: (dimension) => setState(() => _tab = dimension),
          ),
      ],
    );
  }

  Widget _buildTable(
    _Shown shown,
    List<Widget> overview,
    EdgeInsets padding,
    ScrollCacheExtent? cacheExtent,
    double width,
  ) {
    final (_, scope) = _scopeOf(shown);
    return CustomScrollView(
      key: usageStoreKey,
      controller: _controller,
      scrollCacheExtent: cacheExtent,
      slivers: [
        // Rows would show between the app bar and the table's pinned header.
        PinnedHeaderSliver(
          child: ColoredBox(
            color: SurfaceLevel.page.colorOf(context.colorScheme),
            child: SizedBox(height: padding.top),
          ),
        ),
        SliverPadding(
          padding: padding.copyWith(top: 0),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: overview,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.only(top: 16),
                sliver: UsageTable(
                  width: width - padding.horizontal,
                  scope: scope,
                  range: shown.range,
                  from: shown.from,
                  to: shown.to,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final mobile = ref.watch(isMobileViewProvider);
    final (shown, failed) = _read(mobile: mobile);
    final recording = ref.watch(
      appSettingProvider.select((state) => state.trafficStatistics),
    );
    final history = recording ? null : ref.watch(usageRecordedProvider);
    final recorded = history == null || history.hasError ? true : history.value;
    final loading = recorded == null || (recorded && shown == null && !failed);
    return Scaffold(
      title: l.trafficUsage,
      iconActions: [
        IconButtonData(
          glyph: AppGlyphs.delete,
          tooltip: l.usageClear,
          onPressed: () => unawaited(_handleClear()),
        ),
        IconButtonData(
          glyph: AppGlyphs.refresh,
          tooltip: l.usageRefresh,
          isLoading: _refreshing,
          onPressed: () => unawaited(_handleRefresh()),
        ),
      ],
      isLoading: loading,
      body: loading
          ? const SizedBox.expand()
          : !recorded
          ? NullStatus(
              label: l.usageOff,
              description: l.usageOffDesc,
              illustration: NullStatusIllustration.usage,
              action: TonalButton(
                size: TonalButtonSize.bar,
                label: l.turnOn,
                onPressed: () => turnOnUsage(ref),
              ),
            )
          : failed
          ? NullStatus(
              label: l.readFailed,
              illustration: NullStatusIllustration.error,
              action: TonalButton(
                size: TonalButtonSize.bar,
                label: l.retry,
                onPressed: () {
                  ref.invalidate(usageBarsProvider);
                  ref.invalidate(usageTopProvider);
                  ref.invalidate(usageRuleHitsProvider);
                },
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final overview = _overview(
                  shown!,
                  recording: recording,
                  wide: constraints.maxWidth >= _columnsFrom,
                );
                final padding = context.listInsets.page(
                  top: context.contentTopPadding,
                  bottom: 20 + context.bottomInset,
                );
                return ArrivalCacheExtentBuilder(
                  builder: (cacheExtent) => mobile
                      ? _buildList(shown, overview, padding, cacheExtent)
                      : _buildTable(
                          shown,
                          overview,
                          padding,
                          cacheExtent,
                          constraints.maxWidth,
                        ),
                );
              },
            ),
    );
  }
}

class _RuleHits extends StatelessWidget {
  const _RuleHits({
    required this.hits,
    required this.failed,
    required this.onRetry,
    required this.scope,
    required this.range,
    required this.from,
    required this.to,
  });

  final List<UsageRuleHit> hits;
  final bool failed;
  final VoidCallback onRetry;
  final String scope;
  final UsageRange range;
  final int from;
  final int to;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final hit in hits)
        if (hit.rule.isNotEmpty || hit.payload.isNotEmpty) hit,
    ];
    final total = shown.fold(0, (sum, hit) => sum + hit.hits);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeader(title: context.appLocalizations.usageRuleHits),
        if (failed)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 116),
            child: Card(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.appLocalizations.readFailed,
                      style: AppTextStyle.subheadline
                          .of(context)
                          .copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    TonalButton(
                      size: TonalButtonSize.bar,
                      label: context.appLocalizations.retry,
                      onPressed: onRetry,
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (shown.isEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 116),
            child: Card(
              child: Center(
                child: Text(
                  context.appLocalizations.noData,
                  style: AppTextStyle.subheadline
                      .of(context)
                      .copyWith(color: context.colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 116),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    for (final hit in shown)
                      SizedBox(
                        width: 220,
                        child: _RuleHitCard(
                          hit: hit,
                          ratio: total == 0 ? 0 : hit.hits / total,
                          onTap: () => showUsageDetail(
                            context,
                            dimension: UsageDimension.rule,
                            name: hit.payload,
                            scope: scope,
                            range: range,
                            from: from,
                            to: to,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RuleHitCard extends StatelessWidget {
  const _RuleHitCard({
    required this.hit,
    required this.ratio,
    required this.onTap,
  });

  final UsageRuleHit hit;
  final double ratio;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final rule = hit.rule == 'Match' ? l.fallbackRule : hit.rule;
    final name = hit.payload.isEmpty ? rule : hit.payload;
    return Card(
      onPressed: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _RatioRing(
                ratio: ratio,
                child: Text(
                  '${(ratio * 100).round()}%',
                  maxLines: 1,
                  style: AppTextStyle.caption1.of(context, emphasized: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.subheadline.of(context, emphasized: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: Divider.colorOf(context)),
          const SizedBox(height: 8),
          Row(
            children: [
              if (hit.rule.isNotEmpty)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: ShapeDecoration(
                      color: colorScheme.primaryContainer,
                      shape: AppShape.full,
                    ),
                    child: Text(
                      rule,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.caption1
                          .of(context)
                          .copyWith(color: colorScheme.onPrimaryContainer),
                    ),
                  ),
                ),
              Expanded(
                child: Text(
                  '${l.usageHits(hit.hits)} · '
                  '${dashboardTraffic(hit.up + hit.down)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: AppTextStyle.caption2
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatioRing extends StatelessWidget {
  const _RatioRing({required this.ratio, required this.child});

  final double ratio;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return SizedBox.square(
      dimension: 44,
      child: CustomPaint(
        painter: _RatioRingPainter(
          ratio: ratio,
          color: colorScheme.primary,
          trackColor: SurfaceLevel.inset.colorOf(colorScheme),
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RatioRingPainter extends CustomPainter {
  const _RatioRingPainter({
    required this.ratio,
    required this.color,
    required this.trackColor,
  });

  final double ratio;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.0;
    final radius = (size.shortestSide - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    if (ratio <= 0) {
      return;
    }
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      ratio.clamp(0, 1) * 2 * math.pi,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RatioRingPainter old) =>
      old.ratio != ratio || old.color != color || old.trackColor != trackColor;
}

class _OffNotice extends ConsumerWidget {
  const _OffNotice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    return generateGroup([
      DecorationListItem(
        title: Text(l.usageOff),
        subtitle: Text(l.usageOffNotice),
        trailing: TonalButton(
          label: l.turnOn,
          onPressed: () => turnOnUsage(ref),
        ),
      ),
    ]);
  }
}

class _Rankings extends StatelessWidget {
  const _Rankings({
    required this.tops,
    required this.tab,
    required this.total,
    required this.note,
    required this.scope,
    required this.range,
    required this.from,
    required this.to,
    required this.onTab,
  });

  final List<(UsageDimension, UsageTop)> tops;
  final UsageDimension? tab;
  final int total;
  final String? note;
  final String scope;
  final UsageRange range;
  final int from;
  final int to;
  final ValueChanged<UsageDimension> onTab;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final (dimension, top) = tops.firstWhere(
      (entry) => entry.$1 == tab,
      orElse: () => tops.first,
    );
    final rows = top.rows;
    final note = this.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeader(
          title: l.usageRankings,
          trailing: note == null
              ? null
              : Text(note, style: context.listCaptionStyle),
        ),
        SegmentedControl<UsageDimension>(
          segments: [
            for (final (dimension, _) in tops)
              (dimension, usageDimensionTitle(context, dimension)),
          ],
          value: dimension,
          onChanged: onTab,
        ),
        const SizedBox(height: 12),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              l.usageNoTraffic,
              textAlign: TextAlign.center,
              style: AppTextStyle.subheadline
                  .of(context)
                  .copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
          )
        else
          generateGroup([
            for (final row in rows)
              MemoBuilder(
                inputs: [dimension, row, total, scope, range, from, to],
                builder: (context) => UsageRankingRow(
                  dimension: dimension,
                  rank: row,
                  ratio: total == 0 ? 0 : row.total / total,
                  onTap: usageIsFolded(dimension, row.name)
                      ? null
                      : () => showUsageDetail(
                          context,
                          dimension: dimension,
                          name: row.name,
                          scope: scope,
                          range: range,
                          from: from,
                          to: to,
                        ),
                ),
              ),
            if (top.count > rows.length)
              _buildAll(context, dimension, top.count),
          ]),
      ],
    );
  }

  Widget _buildAll(BuildContext context, UsageDimension dimension, int count) {
    final l = context.appLocalizations;
    return DecorationListItem(
      title: Text(switch (dimension) {
        UsageDimension.app => l.usageAllApps,
        UsageDimension.domain || UsageDimension.host => l.usageAllDomains,
        UsageDimension.node => l.usageAllNodes,
        UsageDimension.policy => l.usageAllPolicies,
        UsageDimension.profile => l.usageAllProfiles,
        UsageDimension.rule => l.usageRuleHits,
      }),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text('$count', style: context.listValueStyle.toTabular),
          GlyphIcon(
            AppGlyphs.chevronForward,
            size: 16,
            color: context.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      onPressed: () => BaseNavigator.push(
        context,
        UsageAllView(
          dimension: dimension,
          scope: scope,
          range: range,
          from: from,
          to: to,
        ),
      ),
    );
  }
}

class UsageRankingRow extends ConsumerWidget {
  const UsageRankingRow({
    super.key,
    required this.dimension,
    required this.rank,
    required this.ratio,
    required this.onTap,
  });

  final UsageDimension dimension;
  final UsageRank rank;
  final double ratio;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = context.colorScheme;
    final name = usageItemName(context, ref, dimension, rank.name);
    final folded = usageIsFolded(dimension, rank.name);
    return DecorationListItem(
      onPressed: onTap,
      leading: dimension == UsageDimension.app
          ? UsageAppMark(name: rank.name, shown: name, size: 36)
          : Container(
              width: 36,
              height: 36,
              decoration: ShapeDecoration(
                color: colorScheme.primaryContainer,
                shape: AppShape.all(AppCorner.md),
              ),
              alignment: Alignment.center,
              child: GlyphIcon(
                switch (dimension) {
                  UsageDimension.policy => AppGlyphs.proxies,
                  UsageDimension.node => AppGlyphs.computer,
                  UsageDimension.domain || UsageDimension.host => AppGlyphs.dns,
                  UsageDimension.profile => AppGlyphs.profiles,
                  UsageDimension.app => AppGlyphs.dashboard,
                  UsageDimension.rule => AppGlyphs.target,
                },
                size: 20,
                color: colorScheme.primary,
              ),
            ),
      title: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: folded
                  ? TextStyle(color: colorScheme.onSurfaceVariant)
                  : null,
            ),
          ),
          Text(
            dashboardTraffic(rank.total),
            style: context.listValueStyle.toTabular,
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            UsageShareBar(ratio),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '↓ ${dashboardTraffic(rank.down)}  '
                    '↑ ${dashboardTraffic(rank.up)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.footnote
                        .of(context)
                        .copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ),
                Text(
                  '${(ratio * 100).toStringAsFixed(1)}%',
                  style: AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

int usageLargest(List<UsageRank> rows) =>
    rows.fold(1, (value, row) => value > row.total ? value : row.total);

String usageItemName(
  BuildContext context,
  WidgetRef ref,
  UsageDimension dimension,
  String name,
) {
  return usageShownName(
    context.appLocalizations,
    dimension,
    name,
    label: dimension == UsageDimension.app && name.isNotEmpty
        ? ref.watch(appLabelProvider(name)).value
        : null,
  );
}

/// The names folded together have no one item to open.
bool usageIsFolded(UsageDimension dimension, String name) =>
    name.isEmpty && dimension != UsageDimension.app;

class UsageRankRow extends ConsumerWidget {
  const UsageRankRow({
    super.key,
    required this.dimension,
    required this.rank,
    required this.largest,
    this.onTap,
  });

  final UsageDimension dimension;
  final UsageRank rank;
  final int largest;
  final VoidCallback? onTap;

  static const _verticalPadding = 11.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = rank.total;
    final name = usageItemName(context, ref, dimension, rank.name);
    final folded = usageIsFolded(dimension, rank.name);
    final mark = dimension == UsageDimension.app
        ? UsageAppMark(name: rank.name, shown: name)
        : null;
    return DecorationListItem(
      minVerticalPadding: _verticalPadding,
      leading: mark,
      onPressed: folded ? null : onTap,
      title: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: folded
                  ? TextStyle(color: context.colorScheme.onSurfaceVariant)
                  : null,
            ),
          ),
          Text(
            dashboardTraffic(total),
            style: context.listValueStyle.toTabular,
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 7),
        child: UsageShareBar(total / largest),
      ),
    );
  }
}

class UsageShareBar extends StatelessWidget {
  const UsageShareBar(this.share, {super.key});

  final double share;

  @override
  Widget build(BuildContext context) {
    return ClipRSuperellipse(
      borderRadius: AppRadius.full,
      child: SizedBox(
        height: 4,
        child: ColoredBox(
          color: SurfaceLevel.inset.colorOf(context.colorScheme),
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: share.clamp(0.02, 1),
            child: ColoredBox(color: context.colorScheme.primary),
          ),
        ),
      ),
    );
  }
}

class UsageAppMark extends StatelessWidget implements ListLeadingSpace {
  const UsageAppMark({
    super.key,
    required this.name,
    required this.shown,
    this.size = 40,
  });

  final String name;
  final String shown;
  final double size;

  @override
  ListLeadingFit leadingFitIn(BuildContext context) =>
      ListLeadingFit.ink(appIconMarginOf(size));

  @override
  Widget build(BuildContext context) {
    return OwnPackageIcon(
      packageName: name,
      size: size,
      builder: (context, icon) => SizedBox.square(
        dimension: size,
        child:
            icon ??
            Center(
              child: InsetWell(
                size: appIconBodyOf(size),
                label: shown.characters.first.toUpperCase(),
                style: AppTextStyle.body.of(context, emphasized: true),
              ),
            ),
      ),
    );
  }
}
