import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _bottomRowHeight = 24.0;
const _nowIconSize = 14.0;
const _nowGap = 4.0;
const _brandIconTilePadding = 6.0;
const _brandIconTileShrink = 12.0;

({
  double inset,
  double nameIconGap,
  double metaGap,
  double bottomGap,
  double brandIconSize,
})
_cardMetrics(ProxyCardType cardType) => switch (cardType) {
  ProxyCardType.compact => (
    inset: 8.0,
    nameIconGap: 6.0,
    metaGap: 4.0,
    bottomGap: 8.0,
    brandIconSize: 40.0,
  ),
  ProxyCardType.standard => (
    inset: 12.0,
    nameIconGap: 8.0,
    metaGap: 6.0,
    bottomGap: 8.0,
    brandIconSize: 48.0,
  ),
  ProxyCardType.loose => (
    inset: 16.0,
    nameIconGap: 8.0,
    metaGap: 8.0,
    bottomGap: 10.0,
    brandIconSize: 56.0,
  ),
};

/// The header height the grid's sliver offsets are measured with; it has to
/// match the card below.
double groupIconCardHeightOf(
  ProxyCardType cardType,
  ProxiesIconStyle iconStyle,
) {
  final measure = globalState.measure;
  final metrics = _cardMetrics(cardType);
  final rowHeight = iconStyle == ProxiesIconStyle.hidden
      ? measure.textHeight(AppTextStyle.callout)
      : metrics.brandIconSize;
  return metrics.inset * 2 +
      rowHeight +
      metrics.metaGap +
      measure.textHeight(AppTextStyle.caption1) +
      metrics.bottomGap +
      _bottomRowHeight;
}

/// The formal card style's group header: name and brand icon on top, the
/// type and availability share under it, and the current pick with its
/// delay pill along the bottom. Tapping the card folds the group, tapping
/// the pill tests it.
class GroupIconCard extends ConsumerWidget {
  const GroupIconCard({
    super.key,
    required this.group,
    required this.cardType,
    required this.iconStyle,
    required this.unfolded,
    this.floating = 0,
    this.lift = 0,
    required this.onChange,
    required this.onDelayTest,
  });

  final Group group;
  final ProxyCardType cardType;
  final ProxiesIconStyle iconStyle;
  final bool unfolded;
  final double floating;
  final double lift;
  final VoidCallback onChange;
  final VoidCallback onDelayTest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupName = group.name;
    final colorScheme = context.colorScheme;
    final level = floating > 0
        ? SurfaceLevel.floatingOf(colorScheme)
        : context.raisedSurfaceLevel;
    final radius = AppCorner.xl.ap(context);
    final metrics = _cardMetrics(cardType);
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
        padding: const EdgeInsets.all(4),
        child: SurfaceScope(
          // Card fills one level above its scope.
          level: SurfaceLevel.values[level.index - 1],
          child: Card(
            enterActionsOnRight: true,
            enterAnimated: false,
            radius: radius - 4,
            onPressed: onChange,
            child: Padding(
              padding: EdgeInsets.all(metrics.inset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: EmojiText(
                          groupName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.callout.of(
                            context,
                            emphasized: true,
                          ),
                        ),
                      ),
                      if (iconStyle != ProxiesIconStyle.hidden) ...[
                        SizedBox(width: metrics.nameIconGap),
                        _GroupBrandIcon(
                          src: group.icon,
                          name: groupName,
                          size: metrics.brandIconSize,
                          iconStyle: iconStyle,
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: metrics.metaGap),
                  _GroupAvailability(group: group),
                  const Spacer(),
                  _GroupBottomRow(
                    group: group,
                    iconStyle: iconStyle,
                    onDelayTest: onDelayTest,
                  ),
                ],
              ),
            ),
          ),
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

/// The group brand icon as the icon style renders it: a raised tile, the
/// bare icon, or nothing.
class _GroupBrandIcon extends StatelessWidget {
  const _GroupBrandIcon({
    required this.src,
    required this.name,
    required this.size,
    required this.iconStyle,
  });

  final String src;
  final String name;
  final double size;
  final ProxiesIconStyle iconStyle;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.merge(
      data: IconThemeData(
        size: size - _brandIconTileShrink.ap(context),
        color: context.colorScheme.onSurfaceVariant,
      ),
      child: CommonTargetIcon(src: src, fallback: GroupMonogram(name)),
    );
    return switch (iconStyle) {
      ProxiesIconStyle.filled => SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: context.raisedSurfaceLevel.colorOf(context.colorScheme),
            shape: AppShape.all(
              AppCorner.xl.ap(context) - _brandIconTileShrink,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(_brandIconTilePadding.ap(context)),
            child: icon,
          ),
        ),
      ),
      ProxiesIconStyle.plain => SizedBox.square(
        dimension: size,
        child: IconTheme.merge(
          data: IconThemeData(
            size: size,
            color: context.colorScheme.primary,
          ),
          child: CommonTargetIcon(src: src, fallback: GroupMonogram(name)),
        ),
      ),
      ProxiesIconStyle.hidden => const SizedBox.shrink(),
    };
  }
}

/// The type word and the share of members with a live delay: a member
/// counts when its latest recorded delay is above zero, against the
/// group's full size.
class _GroupAvailability extends ConsumerWidget {
  const _GroupAvailability({required this.group});

  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final delayMap = ref.watch(delayDataSourceProvider);
    final defaultTestUrl = ref.watch(realTestUrlProvider());
    final delays =
        delayMap[group.testUrl.takeFirstValid([defaultTestUrl])] ?? const {};
    final available = group.all
        .where((proxy) => (delays[proxy.name] ?? 0) > 0)
        .length;
    return Text(
      '${group.type.name.toUpperCase()} · $available/${group.all.length}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyle.caption1.of(context).toLight,
    );
  }
}

class _GroupBottomRow extends ConsumerWidget {
  const _GroupBottomRow({
    required this.group,
    required this.iconStyle,
    required this.onDelayTest,
  });

  final Group group;
  final ProxiesIconStyle iconStyle;
  final VoidCallback onDelayTest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: _bottomRowHeight,
      child: Row(
        children: [
          Expanded(child: _SelectedProxy(group: group)),
          const SizedBox(width: 8),
          _SelectedDelay(group: group, onDelayTest: onDelayTest),
          if (iconStyle == ProxiesIconStyle.filled)
            SizedBox(width: _brandIconTilePadding.ap(context)),
        ],
      ),
    );
  }
}

/// The selected node, with its group icon when it has one. A load-balance
/// group has no pick, so it shows its state instead.
class _SelectedProxy extends ConsumerWidget {
  const _SelectedProxy({required this.group});

  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proxyName = ref
        .watch(selectedProxyNameProvider(group.name))
        .takeFirstValid([]);
    final muted = context.colorScheme.onSurfaceVariant;
    if (proxyName.isEmpty) {
      if (group.type != GroupType.LoadBalance) {
        return const SizedBox.shrink();
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlyphIcon(AppGlyphs.checkCircle, size: _nowIconSize, color: muted),
          const SizedBox(width: _nowGap),
          Flexible(
            child: Text(
              group.type.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.caption1
                  .of(context, emphasized: true)
                  .toLight,
            ),
          ),
        ],
      );
    }
    final icon = ref.watch(
      groupsProvider.select((groups) => groups.getGroup(proxyName)?.icon ?? ''),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlyphIcon(AppGlyphs.checkCircle, size: _nowIconSize, color: muted),
        const SizedBox(width: _nowGap),
        if (icon.isNotEmpty) ...[
          SizedBox.square(
            dimension: 16,
            child: CommonTargetIcon(src: icon),
          ),
          const SizedBox(width: _nowGap),
        ],
        Flexible(
          child: EmojiText(
            proxyName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.caption1.of(context, emphasized: true).toLight,
          ),
        ),
      ],
    );
  }
}

/// The selected node's delay as a pill; tapping it tests the group, the
/// same test the list header's bolt button runs.
class _SelectedDelay extends ConsumerWidget {
  const _SelectedDelay({required this.group, required this.onDelayTest});

  final Group group;
  final VoidCallback onDelayTest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupName = group.name;
    final proxyName = ref
        .watch(selectedProxyNameProvider(groupName))
        .takeFirstValid([]);
    if (proxyName.isEmpty) {
      return const SizedBox.shrink();
    }
    final isDelayTesting = ref.watch(
      delayTestingGroupsProvider.select((state) => state.contains(groupName)),
    );
    final delay = ref.watch(
      delayProvider(proxyName: proxyName, testUrl: group.testUrl),
    );
    final colorScheme = context.colorScheme;
    final color = isDelayTesting
        ? colorScheme.onSurfaceVariant
        : colorScheme.delayColor(delay) ?? colorScheme.onSurfaceVariant;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isDelayTesting ? null : onDelayTest,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: color.withValues(alpha: 0.15),
          shape: AppShape.full,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: isDelayTesting
              ? const ActivityIndicator(size: 14)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlyphIcon(AppGlyphs.bolt, size: 12, color: color),
                    const SizedBox(width: 3),
                    Text(
                      delay == null
                          ? context.appLocalizations.delayTest
                          : delay > 0
                          ? '$delay ms'
                          : delayFailureText(delay, context.appLocalizations),
                      maxLines: 1,
                      style: AppTextStyle.caption2
                          .of(context, emphasized: true)
                          .copyWith(color: color),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
