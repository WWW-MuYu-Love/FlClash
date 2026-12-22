import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/database/usage.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/usage_period.dart';
import 'package:fl_clash/providers/action.dart';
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

const _dimensions = [
  UsageDimension.policy,
  UsageDimension.node,
  UsageDimension.domain,
  UsageDimension.profile,
  UsageDimension.app,
];

typedef _Shown = ({
  UsageRange range,
  int? selected,
  int from,
  int to,
  List<UsageSum> bars,
  List<UsageTop> tops,
  List<UsageRuleHit> ruleHits,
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
  var _today = _currentDay();
  int? _selected;
  var _tab = UsageDimension.policy;
  _Shown? _shown;

  static DateTime _currentDay() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Duration get pollInterval => const Duration(minutes: 1);

  // Only on showing the page: the minute's take that follows is the app's, and
  // on Android the service's.
  @override
  void didStartPolling() {
    unawaited(ref.read(usageActionProvider.notifier).collect());
  }

  @override
  Future<void> poll(PollGuard isCurrent) async {
    if (_currentDay() != _today) {
      setState(() {
        _today = _currentDay();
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
    await usageDatabase.clear();
    if (!mounted) {
      return;
    }
    setState(() {
      _offset = 0;
      _selected = null;
      _shown = null;
    });
  }

  void _show(UsagePeriod period, int offset) {
    setState(() {
      _period = period;
      _offset = offset;
      _selected = null;
    });
  }

  /// The last period read in full, so a switch never empties the page.
  _Shown? _read() {
    final range = UsageRange(_period, _offset, _today);
    // An hour has only its total stored, so the rankings stay on its day.
    final day = _period == UsagePeriod.day || _selected == null
        ? null
        : usageDay(range.dateOfBar(_selected!));
    final from = day ?? range.from;
    final to = day ?? range.to;
    final bars = ref.watch(usageBarsProvider(range)).value;
    final tops = [
      for (final dimension in _dimensions)
        ref.watch(usageTopProvider(dimension, from, to)),
    ];
    final ruleHits = ref.watch(usageRuleHitsProvider(from, to));
    if (bars != null &&
        tops.every((top) => top.hasValue || top.hasError) &&
        (ruleHits.hasValue || ruleHits.hasError)) {
      _shown = (
        range: range,
        selected: _selected,
        from: from,
        to: to,
        bars: bars,
        tops: [
          for (final top in tops)
            top.value ?? (rows: const <UsageRank>[], count: 0),
        ],
        ruleHits: ruleHits.value ?? const [],
      );
    }
    return _shown;
  }

  List<Widget> _items(
    _Shown shown, {
    required bool recording,
    required bool wide,
  }) {
    final l = context.appLocalizations;
    final (:range, :selected, :from, :to, :bars, :tops, :ruleHits) = shown;
    final hour = range.period == UsagePeriod.day && selected != null;
    final note = hour ? l.usageAllDay(usageRangeTitle(context, range)) : null;
    final scope =
        note ??
        (selected == null
            ? usageRangeTitle(context, range)
            : usageBarName(context, range, selected));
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
    final total = selected == null
        ? bars.fold(0, (sum, bar) => sum + bar.total)
        : bars[selected].total;
    final tabIndex = _dimensions.indexOf(_tab);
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
      const SizedBox(height: 12),
      _RuleHits(
        hits: ruleHits,
        scope: scope,
        range: range,
        from: from,
        to: to,
      ),
      _Rankings(
        dimension: _tab,
        top: tops[tabIndex],
        total: total,
        note: note,
        scope: scope,
        range: range,
        from: from,
        to: to,
        onTab: (dimension) => setState(() => _tab = dimension),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final shown = _read();
    final recording = ref.watch(
      appSettingProvider.select((state) => state.trafficStatistics),
    );
    final history = recording ? null : ref.watch(usageRecordedProvider);
    final recorded = history == null || history.hasError ? true : history.value;
    final loading = recorded == null || (recorded && shown == null);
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
          onPressed: () =>
              unawaited(ref.read(usageActionProvider.notifier).collect()),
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
          : LayoutBuilder(
              builder: (context, constraints) {
                final items = _items(
                  shown!,
                  recording: recording,
                  wide: constraints.maxWidth >= _columnsFrom,
                );
                final padding = context.listInsets.page(
                  top: context.contentTopPadding,
                  bottom: 20 + context.bottomInset,
                );
                return SingleChildScrollView(
                  controller: _controller,
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: items,
                  ),
                );
              },
            ),
    );
  }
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

class _RuleHits extends StatelessWidget {
  const _RuleHits({
    required this.hits,
    required this.scope,
    required this.range,
    required this.from,
    required this.to,
  });

  final List<UsageRuleHit> hits;
  final String scope;
  final UsageRange range;
  final int from;
  final int to;

  @override
  Widget build(BuildContext context) {
    final total = hits.fold(0, (sum, hit) => sum + hit.hits);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeader(title: context.appLocalizations.usageRuleHits),
        if (hits.isEmpty)
          SizedBox(
            height: 116,
            child: Card(
              child: Center(
                child: Text(
                  context.appLocalizations.noData,
                  style: AppTextStyle.subheadline.of(context).copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 116,
            child: ListView.separated(
            scrollDirection: Axis.horizontal,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemCount: hits.length,
            itemBuilder: (context, index) {
              final hit = hits[index];
              return SizedBox(
                width: 220,
                child: _RuleHitCard(
                  hit: hit,
                  ratio: total == 0 ? 0 : hit.hits / total,
                  onTap: hit.payload.isEmpty
                      ? null
                      : () => showUsageDetail(
                          context,
                          dimension: UsageDimension.rule,
                          name: hit.payload,
                          scope: scope,
                          range: range,
                          from: from,
                          to: to,
                        ),
                ),
              );
            },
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
    final name = hit.payload.isEmpty ? hit.rule : hit.payload;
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: ShapeDecoration(
                    color: colorScheme.primaryContainer,
                    shape: AppShape.full,
                  ),
                  child: Text(
                    hit.rule,
                    maxLines: 1,
                    style: AppTextStyle.caption1
                        .of(context)
                        .copyWith(color: colorScheme.onPrimaryContainer),
                  ),
                ),
              Expanded(
                child: Text(
                  '${l.usageHits(hit.hits)} · '
                  '${dashboardTraffic(hit.up + hit.down)}',
                  maxLines: 1,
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

class _Rankings extends StatelessWidget {
  const _Rankings({
    required this.dimension,
    required this.top,
    required this.total,
    required this.note,
    required this.scope,
    required this.range,
    required this.from,
    required this.to,
    required this.onTab,
  });

  final UsageDimension dimension;
  final UsageTop top;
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
    final rows = top.rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeader(
          title: l.usageRankings,
          trailing: note == null
              ? null
              : Text(note!, style: context.listCaptionStyle),
        ),
        SegmentedControl<UsageDimension>(
          segments: [
            (UsageDimension.policy, l.strategy),
            (UsageDimension.node, l.nodes),
            (UsageDimension.domain, l.domain),
            (UsageDimension.profile, l.profile),
            (UsageDimension.app, l.usageApps),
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
                builder: (context) => _RankRow(
                  dimension: dimension,
                  rank: row,
                  ratio: total == 0 ? 0 : (row.up + row.down) / total,
                  onTap: row.name.isEmpty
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
            if (top.count > rows.length) _buildAll(context),
          ]),
      ],
    );
  }

  Widget _buildAll(BuildContext context) {
    final l = context.appLocalizations;
    return DecorationListItem(
      title: Text(switch (dimension) {
        UsageDimension.policy => l.usageAllPolicies,
        UsageDimension.node => l.usageAllNodes,
        UsageDimension.domain || UsageDimension.host => l.usageAllDomains,
        UsageDimension.profile => l.usageAllProfiles,
        UsageDimension.app => l.usageAllApps,
        UsageDimension.rule => l.usageRuleHits,
      }),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text('${top.count}', style: context.listValueStyle.toTabular),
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

class _RankRow extends ConsumerWidget {
  const _RankRow({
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
    final glyph = switch (dimension) {
      UsageDimension.policy => AppGlyphs.proxies,
      UsageDimension.node => AppGlyphs.computer,
      UsageDimension.domain || UsageDimension.host => AppGlyphs.dns,
      UsageDimension.profile => AppGlyphs.profiles,
      UsageDimension.app => AppGlyphs.dashboard,
      UsageDimension.rule => AppGlyphs.target,
    };
    return DecorationListItem(
      onPressed: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: ShapeDecoration(
          color: colorScheme.primaryContainer,
          shape: AppShape.all(10),
        ),
        alignment: Alignment.center,
        child: GlyphIcon(glyph, size: 20, color: colorScheme.primary),
      ),
      title: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          Text(
            dashboardTraffic(rank.up + rank.down),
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
            ClipRSuperellipse(
              borderRadius: AppRadius.full,
              child: SizedBox(
                height: 4,
                child: ColoredBox(
                  color: SurfaceLevel.inset.colorOf(colorScheme),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: ratio.clamp(0, 1),
                    child: ColoredBox(color: colorScheme.primary),
                  ),
                ),
              ),
            ),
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

int usageLargest(List<UsageRank> rows) => rows.fold(
  1,
  (value, row) => value > row.up + row.down ? value : row.up + row.down,
);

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
    final total = rank.up + rank.down;
    final name = usageItemName(context, ref, dimension, rank.name);
    // The names folded together have no one item to open.
    final folded = rank.name.isEmpty && dimension != UsageDimension.app;
    final mark = dimension == UsageDimension.app
        ? UsageAppMark(name: rank.name, shown: name)
        : null;
    return DecorationListItem(
      minVerticalPadding: _verticalPadding,
      minHeight: mark == null
          ? null
          : math.max(
              context.listRowHeight,
              mark.visibleSize(context) + 2 * _verticalPadding,
            ),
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
        child: ClipRSuperellipse(
          borderRadius: AppRadius.full,
          child: SizedBox(
            height: 4,
            child: ColoredBox(
              color: SurfaceLevel.inset.colorOf(context.colorScheme),
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: (total / largest).clamp(0.02, 1),
                child: ColoredBox(color: context.colorScheme.primary),
              ),
            ),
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

  /// What the icon draws of its [size], without the margin it declares.
  double visibleSize(BuildContext context) =>
      size - 2 * leadingFitIn(context).ink;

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
