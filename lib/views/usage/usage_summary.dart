import 'dart:math' as math;

import 'package:clock/clock.dart' show clock;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/usage.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/usage_period.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/run.dart';
import 'package:fl_clash/providers/usage.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/percent_ring.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'usage_bars.dart';

String usageRangeTitle(BuildContext context, UsageRange range) =>
    _usageRangeName(context, range) ?? usageRangeDates(context, range);

String? _usageRangeName(BuildContext context, UsageRange range) {
  final l = context.appLocalizations;
  return switch ((range.period, range.offset)) {
    (UsagePeriod.day, 0) => l.usageToday,
    (UsagePeriod.day, 1) => l.usageYesterday,
    (UsagePeriod.week, 0) => l.usageThisWeek,
    (UsagePeriod.week, 1) => l.usageLastWeek,
    (UsagePeriod.month, 0) => l.usageThisMonth,
    (UsagePeriod.month, 1) => l.usageLastMonth,
    _ => null,
  };
}

String _usageRangeAge(BuildContext context, UsageRange range) {
  final l = context.appLocalizations;
  return switch (range.period) {
    UsagePeriod.day => l.daysAgo(range.offset),
    UsagePeriod.week => l.weeksAgo(range.offset),
    UsagePeriod.month => l.monthsAgo(range.offset),
  };
}

String usageRangeDates(BuildContext context, UsageRange range) {
  final locale = Localizations.localeOf(context).toString();
  final day = DateFormat.MMMd(locale);
  return switch (range.period) {
    UsagePeriod.day =>
      '${day.format(range.first)} '
          '${DateFormat.E(locale).format(range.first)}',
    UsagePeriod.week =>
      '${day.format(range.first)} – ${day.format(range.last)}',
    UsagePeriod.month => DateFormat.yMMM(locale).format(range.first),
  };
}

String usageBarName(BuildContext context, UsageRange range, int index) {
  final locale = Localizations.localeOf(context).toString();
  final date = range.dateOfBar(index);
  final day = DateFormat.MMMd(locale).format(date);
  return range.period == UsagePeriod.day
      ? '$day $index:00 – ${index + 1}:00'
      : '$day ${DateFormat.E(locale).format(date)}';
}

TextStyle _secondary(BuildContext context) => AppTextStyle.footnote
    .of(context)
    .toTabular
    .copyWith(color: context.colorScheme.onSurfaceVariant);

/// A card of figures, cornered as the grouped lists under it.
class UsageCard extends StatelessWidget {
  const UsageCard({super.key, required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: AppShape.all(AppCorner.listGroup),
      padding: padding,
      child: child,
    );
  }
}

class UsageFigures extends StatelessWidget {
  const UsageFigures({
    super.key,
    required this.sum,
    this.caption,
    this.style = AppTextStyle.largeTitle,
    this.ringSize = 76,
  });

  final UsageSum sum;
  final String? caption;
  final AppTextStyle style;
  final double ringSize;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final total = sum.total.traffic;
    final secondary = _secondary(context);
    final caption = this.caption;
    return Row(
      spacing: 16,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              if (caption != null)
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: secondary,
                ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text.rich(
                  TextSpan(
                    text: total.value,
                    style: DashboardText.figure(context, style),
                    children: [
                      TextSpan(
                        text: ' ${total.unit}',
                        style: AppTextStyle.subheadline
                            .of(context)
                            .copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final (glyph, label, value) in [
                    (AppGlyphs.arrowDown, l.download, sum.down),
                    (AppGlyphs.arrowUp, l.upload, sum.up),
                  ])
                    Semantics(
                      label: label,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: ShapeDecoration(
                          color: DashboardColors.of(context).tone,
                          shape: AppShape.full,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 3,
                          children: [
                            GlyphIcon(
                              glyph,
                              size: footnoteGlyphSize,
                              color: secondary.color,
                            ),
                            Text(dashboardTraffic(value), style: secondary),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        UsageRing(sum: sum, size: ringSize),
      ],
    );
  }
}

class UsageSplit extends StatelessWidget {
  const UsageSplit({super.key, required this.sum});

  final UsageSum sum;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return Row(
      spacing: 10,
      children: [
        for (final (label, value, color) in [
          (l.usageProxy, sum.proxy, context.colorScheme.primary),
          (l.direct, sum.direct, DashboardColors.of(context).series2),
        ])
          Expanded(
            child: FigureCard(
              dot: color,
              label: label,
              figure: dashboardTraffic(value),
            ),
          ),
      ],
    );
  }
}

class UsageBar extends StatelessWidget {
  const UsageBar({
    super.key,
    required this.sum,
    required this.peak,
    required this.height,
    required this.maxWidth,
    required this.proxy,
    required this.direct,
    this.emptyHeight = 0,
    this.emptyColor,
  });

  final UsageSum sum;
  final int peak;
  final double height;
  final double maxWidth;
  final Color proxy;
  final Color direct;

  /// How much of an hour or day with no traffic is still drawn.
  final double emptyHeight;
  final Color? emptyColor;

  @override
  Widget build(BuildContext context) {
    final track = emptyColor ?? DashboardColors.of(context).track;
    final total = sum.total == 0
        ? emptyHeight
        : math.max(3.0, height * sum.total / peak);
    final lower = sum.proxy == 0
        ? 0.0
        : math.min(total, math.max(2.0, total * sum.proxy / sum.total));
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ClipRSuperellipse(
          clipper: const _BarClipper(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: sum.total == 0 ? track : direct,
                child: SizedBox(height: total - lower),
              ),
              ColoredBox(
                color: proxy,
                child: SizedBox(height: lower),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A bar's corner by its width, so a thin one and a wide one keep one shape.
double usageBarRadius(double width) =>
    math.min(AppCorner.sm, (width / 4).roundToDouble());

RSuperellipse usageBarShape(Rect rect) =>
    AppRadius.all(usageBarRadius(rect.width)).toRSuperellipse(rect);

class _BarClipper extends CustomClipper<RSuperellipse> {
  const _BarClipper();

  @override
  RSuperellipse getClip(Size size) => usageBarShape(Offset.zero & size);

  @override
  bool shouldReclip(_BarClipper oldClipper) => false;
}

class UsageSummary extends StatelessWidget {
  const UsageSummary({
    super.key,
    required this.range,
    required this.bars,
    required this.selected,
    required this.onSelect,
    required this.onOlder,
    required this.onNewer,
    required this.wide,
  });

  static const _blockSpacing = 12.0;

  final UsageRange range;
  final List<UsageSum> bars;
  final int? selected;
  final ValueChanged<int?> onSelect;
  final VoidCallback onOlder;
  final VoidCallback? onNewer;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final selected = this.selected;
    final sum = selected != null && selected < bars.length
        ? bars[selected]
        : usageSumOf(bars);
    final overview = _OverviewCard(
      sum: sum,
      wide: wide,
      // The run's uptime belongs to the current period alone; beside a
      // picked or past period it would read as that period's.
      current: range.offset == 0 && selected == null,
      header: _Header(
        range: range,
        selected: selected,
        onOlder: onOlder,
        onNewer: onNewer,
      ),
    );
    final trend = _TrendCard(
      range: range,
      bars: bars,
      selected: selected,
      onSelect: onSelect,
      wide: wide,
    );
    // Least heights, not fixed ones: larger text grows the cards instead
    // of overflowing them.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (wide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _blockSpacing,
              children: [
                Expanded(child: overview),
                Expanded(child: trend),
              ],
            ),
          )
        else ...[
          overview,
          const SizedBox(height: _blockSpacing),
          trend,
        ],
      ],
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.glyph, required this.title, this.trailing});

  final Glyph glyph;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final trailing = this.trailing;
    return Row(
      spacing: 10,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: ShapeDecoration(
            color: colorScheme.primaryContainer,
            shape: AppShape.all(AppCorner.md),
          ),
          child: Center(
            child: GlyphIcon(glyph, size: 19, color: colorScheme.primary),
          ),
        ),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.headline.of(context),
          ),
        ),
        if (trailing != null)
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: trailing,
            ),
          ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.sum,
    required this.wide,
    required this.current,
    required this.header,
  });

  final UsageSum sum;
  final bool wide;
  final bool current;
  final Widget header;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return UsageCard(
      padding: wide ? LargeCardInsets.wide : LargeCardInsets.narrow,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: wide ? 288 : 256),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 14,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: header,
            ),
            UsageFigures(sum: sum, caption: l.totalTraffic, ringSize: 96),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Expanded(child: _UptimeBox(current: current)),
                  Expanded(child: _SplitBox(sum: sum)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The run's elapsed time, read from when the host says it began as well as
/// from the ticker: a ticker that never started would otherwise leave this
/// at zero for a run that has been up for hours.
class _UptimeBox extends ConsumerWidget {
  const _UptimeBox({required this.current});

  final bool current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final ticked = ref.watch(runTimeProvider);
    final startedAt = ref.watch(
      runStateProvider.select((run) => run.startedAt),
    );
    final sinceStart = startedAt == null
        ? 0
        : clock.now().difference(startedAt).inMilliseconds;
    return ValueListenableBuilder<int?>(
      valueListenable: accumulatedRunElapsed,
      builder: (context, accumulated, _) {
        final running = ticked == null && startedAt == null
            ? 0
            : math.max(ticked ?? 0, math.max(0, sinceStart));
        final elapsed = (accumulated ?? 0) + running;
        final minutes = elapsed ~/ 60000;
        final figure =
            !current ||
                (ticked == null && startedAt == null && accumulated == null)
            ? '—'
            : minutes >= 60
            ? '${minutes ~/ 60} ${l.hours} ${minutes % 60} ${l.minutes}'
            : minutes >= 1
            ? '$minutes ${l.minutes}'
            : '${elapsed ~/ 1000} ${l.seconds}';
        return FigureCard(
          glyph: AppGlyphs.clock,
          label: l.usageUptime,
          figure: figure,
        );
      },
    );
  }
}

class _SplitBox extends StatelessWidget {
  const _SplitBox({required this.sum});

  final UsageSum sum;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colors = DashboardColors.of(context);
    return Card(
      shape: AppShape.all(AppCorner.lg),
      child: Padding(
        padding: figureCardPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 6,
          children: [
            for (final (label, value, color) in [
              (l.usageProxy, sum.proxy, context.colorScheme.primary),
              (l.direct, sum.direct, colors.series2),
            ])
              Row(
                spacing: 6,
                children: [
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: color,
                      shape: AppShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 8),
                  ),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.listCaptionStyle,
                    ),
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        dashboardTraffic(value),
                        maxLines: 1,
                        style: AppTextStyle.headline
                            .of(context, emphasized: true)
                            .toTabular,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({
    required this.range,
    required this.bars,
    required this.selected,
    required this.onSelect,
    required this.wide,
  });

  final UsageRange range;
  final List<UsageSum> bars;
  final int? selected;
  final ValueChanged<int?> onSelect;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colors = DashboardColors.of(context);
    return UsageCard(
      padding: wide ? LargeCardInsets.wide : LargeCardInsets.narrow,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: wide ? 288 : 230),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 14,
          children: [
            _CardTitle(
              glyph: AppGlyphs.speed,
              title: l.usageTrend,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  _LegendDot(
                    color: context.colorScheme.primary,
                    label: l.download,
                  ),
                  _LegendDot(color: colors.series2, label: l.upload),
                ],
              ),
            ),
            _Chart(
              range: range,
              bars: bars,
              selected: selected,
              onSelect: onSelect,
              wide: wide,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(color: color, shape: AppShape.circle),
          child: const SizedBox.square(dimension: 8),
        ),
        Text(label, maxLines: 1, style: _secondary(context)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.range,
    required this.selected,
    required this.onOlder,
    required this.onNewer,
  });

  final UsageRange range;
  final int? selected;
  final VoidCallback onOlder;
  final VoidCallback? onNewer;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final selected = this.selected;
    final title = usageRangeTitle(context, range);
    final subtitle = selected != null
        ? title
        : _usageRangeName(context, range) == null
        ? _usageRangeAge(context, range)
        : usageRangeDates(context, range);
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selected == null
                    ? title
                    : usageBarName(context, range, selected),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.headline.of(context),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _secondary(context),
              ),
            ],
          ),
        ),
        TonalButtonTheme(
          size: TonalButtonSize.section,
          child: TonalButtonGroup(
            size: TonalButtonSize.section,
            children: [
              AppBarActionButton(
                data: IconButtonData(
                  glyph: AppGlyphs.chevronBack,
                  tooltip: l.usagePrevious,
                  onPressed: onOlder,
                ),
              ),
              AppBarActionButton(
                data: IconButtonData(
                  glyph: AppGlyphs.chevronForward,
                  tooltip: l.usageNext,
                  onPressed: onNewer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({
    required this.range,
    required this.bars,
    required this.selected,
    required this.onSelect,
    required this.wide,
  });

  final UsageRange range;
  final List<UsageSum> bars;
  final int? selected;
  final ValueChanged<int?> onSelect;
  final bool wide;

  static const _peakClearance = 8.0;

  static const _wideBarsHeight = 202.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(
          child: UsageBars(
            range: range,
            bars: bars,
            selected: selected,
            onSelect: onSelect,
            height: wide ? _wideBarsHeight : 132,
            wide: wide,
            byDirection: true,
            peakLabelHeight: 2 * _peakClearance,
            peakLabel: (context, peak) => Row(
              spacing: 8,
              children: [
                DefaultTextStyle(
                  style: AppTextStyle.caption2
                      .of(context)
                      .copyWith(color: context.colorScheme.onSurfaceVariant),
                  child: peak,
                ),
                const Expanded(child: Divider(height: 1)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          spacing: UsageBars.spacingOf(range, wide: wide),
          children: [
            for (var index = 0; index < bars.length; index++)
              Expanded(
                child: _AxisLabel(range: range, index: index, wide: wide),
              ),
          ],
        ),
      ],
    );
  }
}

class _AxisLabel extends StatelessWidget {
  const _AxisLabel({
    required this.range,
    required this.index,
    required this.wide,
  });

  final UsageRange range;
  final int index;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = switch (range.period) {
      UsagePeriod.day => index % (wide ? 3 : 6) == 0 ? '$index' : '',
      UsagePeriod.week =>
        usageDay(range.dateOfBar(index)) == usageDay(DateTime.now())
            ? context.appLocalizations.usageToday
            : DateFormat.E(
                Localizations.localeOf(context).toString(),
              ).format(range.dateOfBar(index)),
      UsagePeriod.month => index % (wide ? 5 : 7) == 0 ? '${index + 1}' : '',
    };
    // Wider than its bar on purpose: only every few bars carry one.
    return SizedBox(
      height: math.max(14, 14 * MediaQuery.textScalerOf(context).scale(1)),
      child: OverflowBox(
        minWidth: 0,
        maxWidth: 40,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: AppTextStyle.caption2
              .of(context)
              .copyWith(color: context.colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class UsageRing extends StatefulWidget {
  const UsageRing({super.key, required this.sum, required this.size});

  final UsageSum sum;
  final double size;

  @override
  State<UsageRing> createState() => _UsageRingState();
}

class _UsageRingState extends State<UsageRing>
    with SingleTickerProviderStateMixin {
  static final _blendSpring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 576,
    ratio: 1,
  );

  late final Ticker _ticker = createTicker(_tick);
  final _time = ValueNotifier<double>(0);
  late final UsageSpring _value = UsageSpring(_targetValue, clamp01: true);
  late final UsageSpring _emptyBlend = UsageSpring(_targetEmpty, clamp01: true);
  double _origin = 0;

  bool get _isEmpty => widget.sum.total == 0;
  double get _targetValue => _isEmpty ? 0 : widget.sum.proxyPercent / 100;
  double get _targetEmpty => _isEmpty ? 1 : 0;

  void _tick(Duration elapsed) {
    final t = _origin + elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    final done =
        _value.isDone(t, tolerance: 0.001) &&
        _emptyBlend.isDone(t, tolerance: 0.005);
    if (done) {
      _ticker.stop();
      _value.snap(_value.target, t);
      _emptyBlend.snap(_emptyBlend.target, t);
    }
    _time.value = t;
  }

  void _snap() {
    _ticker.stop();
    final t = _time.value;
    _value.snap(_targetValue, t);
    _emptyBlend.snap(_targetEmpty, t);
  }

  void _retarget() {
    final target = _targetValue;
    final targetEmpty = _targetEmpty;
    if ((_value.target - target).abs() <= 1e-6 &&
        (_emptyBlend.target - targetEmpty).abs() <= 1e-6) {
      return;
    }
    final t = _time.value;
    final delay = !_ticker.isActive
        ? usageRingStagger.inMicroseconds / Duration.microsecondsPerSecond
        : 0.0;
    _value.retarget(target, t, usageSpring, delay: delay);
    _emptyBlend.retarget(targetEmpty, t, _blendSpring, delay: delay);
    if (!_ticker.isActive) {
      _origin = t;
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(UsageRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sum == widget.sum) return;
    if (context.disableAnimations) {
      _snap();
    } else {
      _retarget();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colors = DashboardColors.of(context);
    final on = context.colorScheme.primary;
    final emptyTarget = _isEmpty;
    if (context.disableAnimations && _ticker.isActive) {
      _snap();
    }
    return Semantics(
      label: emptyTarget
          ? l.usageNoTraffic
          : l.usageProxyShare(widget.sum.proxyPercent),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: RepaintBoundary(
          child: ValueListenableBuilder<double>(
            valueListenable: _time,
            builder: (context, t, _) {
              final value = _value.valueAt(t).clamp(0.0, 1.0);
              final emptyMix = _emptyBlend.valueAt(t).clamp(0.0, 1.0);
              final off = Color.lerp(colors.series2, colors.track, emptyMix)!;
              final showDash = emptyTarget && value < 0.005;
              return CustomPaint(
                painter: PercentRingPainter(
                  value: value,
                  strokeScale: 1.12,
                  on: on,
                  off: off,
                ),
                child: Padding(
                  padding: EdgeInsets.all(widget.size * 0.22),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          showDash ? '—' : value.percentText,
                          style: AppTextStyle.headline
                              .of(context, emphasized: true)
                              .toTabular,
                        ),
                        if (!showDash)
                          Text(
                            l.usageProxy,
                            style: AppTextStyle.caption2
                                .of(context)
                                .copyWith(
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
