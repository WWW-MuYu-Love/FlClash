import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/ios_service.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_icon.dart';
import 'font_family.dart';
import 'theme_color.dart';
import 'theme_preview.dart';
import 'theme_text_scale.dart';

class ThemeView extends StatelessWidget {
  const ThemeView({super.key});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return BaseScaffold(
      title: appLocalizations.theme,
      body: ListView(
        padding: EdgeInsets.only(
          top: context.appBarInset,
          bottom: 32 + context.bottomInset,
        ),
        children: [
          const ThemeLivePreview(),
          const SizedBox(height: infoSectionSpacing),
          const _ThemeModeItem(),
          const SizedBox(height: infoSectionSpacing),
          const _PureBlackItem(),
          const SizedBox(height: infoSectionSpacing),
          const ThemePrimaryColorItem(),
          const SizedBox(height: infoSectionSpacing),
          const _EnvWatermarkItem(),
          const SizedBox(height: infoSectionSpacing),
          const _NavigationBarItem(),
          const SizedBox(height: infoSectionSpacing),
          const _TabAnimationItem(),
          const SizedBox(height: infoSectionSpacing),
          const _LiquidGlassItem(),
          if (system.isIOS) ...const [
            SizedBox(height: infoSectionSpacing),
            _LiquidGlassRendererItem(),
          ],
          const SizedBox(height: infoSectionSpacing),
          if (system.isMacOS || system.isWindows) ...const [
            _SidebarBlurItem(),
            SizedBox(height: infoSectionSpacing),
          ],
          const _FilledPrefixIconsItem(),
          const SizedBox(height: infoSectionSpacing),
          const _FontFamilyItem(),
          const SizedBox(height: infoSectionSpacing),
          const ThemeTextScaleItem(),
          if (system.isIOS) ...const [
            SizedBox(height: infoSectionSpacing),
            _AppIconItem(),
          ],
        ],
      ),
    );
  }
}

class _ThemeModeItem extends ConsumerWidget {
  const _ThemeModeItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final themeMode = ref.watch(
      themeSettingProvider.select((state) => state.themeMode),
    );
    final floatingBar = ref.watch(themeFloatingBarProvider);
    final liquidGlass = ref.watch(themeLiquidGlassProvider);
    final light = MiniScreen(
      colorScheme: ref.watch(genColorSchemeProvider(Brightness.light)),
      floatingBar: floatingBar,
      liquidGlass: liquidGlass,
    );
    final dark = MiniScreen(
      colorScheme: ref.watch(genColorSchemeProvider(Brightness.dark)),
      floatingBar: floatingBar,
      liquidGlass: liquidGlass,
    );
    return PreviewChoiceGroup<ThemeMode>(
      info: Info(label: appLocalizations.themeMode, glyph: AppGlyphs.sun),
      value: themeMode,
      choices: [
        PreviewChoice(
          value: ThemeMode.system,
          label: appLocalizations.auto,
          pictogram: MiniScreenThumb(
            screen: MiniSplitScreen(light: light, dark: dark),
          ),
        ),
        PreviewChoice(
          value: ThemeMode.light,
          label: appLocalizations.light,
          pictogram: MiniScreenThumb(screen: light),
        ),
        PreviewChoice(
          value: ThemeMode.dark,
          label: appLocalizations.dark,
          pictogram: MiniScreenThumb(screen: dark),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(themeMode: value));
      },
    );
  }
}

class _PureBlackItem extends ConsumerWidget {
  const _PureBlackItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final pureBlack = ref.watch(
      themeSettingProvider.select((state) => state.pureBlack),
    );
    final floatingBar = ref.watch(themeFloatingBarProvider);
    final liquidGlass = ref.watch(themeLiquidGlassProvider);
    Widget preview(bool pureBlack) => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: ref.watch(
          genColorSchemeProvider(Brightness.dark, pureBlack: pureBlack),
        ),
        floatingBar: floatingBar,
        liquidGlass: liquidGlass,
      ),
    );
    return PreviewChoiceGroup<bool>(
      info: Info(
        label: appLocalizations.pureBlackMode,
        glyph: AppGlyphs.pureBlack,
      ),
      value: pureBlack,
      choices: [
        PreviewChoice(
          value: false,
          label: appLocalizations.standard,
          pictogram: preview(false),
        ),
        PreviewChoice(
          value: true,
          label: appLocalizations.pureBlack,
          pictogram: preview(true),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(pureBlack: value));
      },
    );
  }
}

class _EnvWatermarkItem extends ConsumerWidget {
  const _EnvWatermarkItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final theme = ref.watch(themeSettingProvider);
    final customColor = theme.envWatermarkColor;
    final customEnabled = theme.envWatermark && !theme.envWatermarkFollowTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(
            label: appLocalizations.envWatermark,
            glyph: AppGlyphs.layers,
          ),
        ),
        Padding(
          padding: context.listInsets.page(top: infoSectionContentGap),
          child: generateGroup([
            ConfigToggleItem(
              title: (l) => l.envWatermark,
              selector: themeSettingProvider.select(
                (state) => state.envWatermark,
              ),
              onChanged: (ref, value) => ref
                  .read(themeSettingProvider.notifier)
                  .update((state) => state.copyWith(envWatermark: value)),
            ),
            ConfigToggleItem(
              title: (l) => l.envWatermarkFollowTheme,
              enabled: theme.envWatermark,
              selector: themeSettingProvider.select(
                (state) => state.envWatermarkFollowTheme,
              ),
              onChanged: (ref, value) => ref
                  .read(themeSettingProvider.notifier)
                  .update(
                    (state) => state.copyWith(envWatermarkFollowTheme: value),
                  ),
            ),
            ListItem(
              title: Text(appLocalizations.customColor),
              subtitle: Text(
                '#${((customColor ?? defaultThemeColor) & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
              ),
              trailing: Container(
                width: 28,
                height: 28,
                decoration: ShapeDecoration(
                  color: customColor != null
                      ? Color(customColor)
                      : const Color(defaultThemeColor),
                  shape: AppShape.full,
                ),
              ),
              onTap: customEnabled
                  ? () => showCustomColorSheet(
                      context,
                      customColor != null
                          ? Color(customColor)
                          : const Color(defaultThemeColor),
                      (color) => ref
                          .read(themeSettingProvider.notifier)
                          .update(
                            (state) => state.copyWith(envWatermarkColor: color),
                          ),
                    )
                  : null,
            ),
          ]),
        ),
      ],
    );
  }
}

class _NavigationBarItem extends ConsumerWidget {
  const _NavigationBarItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final floatingBar = ref.watch(themeFloatingBarProvider);
    final liquidGlass = ref.watch(themeLiquidGlassProvider);
    final colorScheme = context.colorScheme;
    return PreviewChoiceGroup<bool>(
      info: Info(
        label: appLocalizations.navigationBarStyle,
        glyph: AppGlyphs.appsList,
      ),
      value: floatingBar,
      choices: [
        PreviewChoice(
          value: true,
          label: appLocalizations.floating,
          pictogram: MiniScreenThumb(
            screen: MiniScreen(
              colorScheme: colorScheme,
              floatingBar: true,
              liquidGlass: liquidGlass,
            ),
          ),
        ),
        PreviewChoice(
          value: false,
          label: appLocalizations.docked,
          pictogram: MiniScreenThumb(
            screen: MiniScreen(colorScheme: colorScheme, floatingBar: false),
          ),
        ),
      ],
      onChanged: (value) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(floatingNavigationBar: value));
      },
    );
  }
}

class _TabAnimationItem extends ConsumerWidget {
  const _TabAnimationItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final tabAnimation = ref.watch(
      appSettingProvider.select((state) => state.tabAnimation),
    );
    final floatingBar = ref.watch(themeFloatingBarProvider);
    final liquidGlass = ref.watch(themeLiquidGlassProvider);
    final colorScheme = context.colorScheme;
    Widget switching(TabAnimation tabAnimation) => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: colorScheme,
        floatingBar: floatingBar,
        liquidGlass: liquidGlass,
        selected: 1,
        previous: 0,
        progress: 0.55,
        tabAnimation: tabAnimation,
      ),
    );
    return PreviewChoiceGroup<TabAnimation>(
      info: Info(label: appLocalizations.tabAnimation, glyph: AppGlyphs.motion),
      value: tabAnimation,
      choices: [
        PreviewChoice(
          value: TabAnimation.slide,
          label: appLocalizations.slide,
          pictogram: switching(TabAnimation.slide),
        ),
        PreviewChoice(
          value: TabAnimation.fade,
          label: appLocalizations.fade,
          pictogram: switching(TabAnimation.fade),
        ),
      ],
      onChanged: (value) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(tabAnimation: value));
      },
    );
  }
}

class _LiquidGlassItem extends ConsumerWidget {
  const _LiquidGlassItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final mode = ref.watch(
      themeSettingProvider.select((state) => state.liquidGlass),
    );
    final colorScheme = context.colorScheme;
    // Floating either way, as a docked bar stays a fill, over the list page,
    // whose rows run on under the bar where glass shows them.
    Widget preview(bool liquidGlass) => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: colorScheme,
        floatingBar: true,
        liquidGlass: liquidGlass,
        selected: 1,
      ),
    );
    return PreviewChoiceGroup<LiquidGlassMode>(
      info: Info(
        label: appLocalizations.liquidGlass,
        glyph: AppGlyphs.liquidGlass,
      ),
      value: mode,
      choices: [
        PreviewChoice(
          value: LiquidGlassMode.none,
          label: appLocalizations.none,
          pictogram: preview(false),
        ),
        PreviewChoice(
          value: LiquidGlassMode.standard,
          label: appLocalizations.standard,
          pictogram: preview(true),
        ),
        PreviewChoice(
          value: LiquidGlassMode.ultra,
          label: appLocalizations.ultra,
          pictogram: preview(true),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(liquidGlass: value));
      },
    );
  }
}

/// iOS only: who draws the glass panes, prism_ui's shader or the
/// system's own UIGlassEffect (iOS 26+; below that the shader draws).
class _LiquidGlassRendererItem extends ConsumerWidget {
  const _LiquidGlassRendererItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final style = ref.watch(
      themeSettingProvider.select((state) => state.liquidGlassStyle),
    );
    final colorScheme = context.colorScheme;
    Widget preview() => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: colorScheme,
        floatingBar: true,
        liquidGlass: true,
        selected: 1,
      ),
    );
    return PreviewChoiceGroup<LiquidGlassRenderer>(
      info: Info(
        label: appLocalizations.liquidGlassStyle,
        glyph: AppGlyphs.liquidGlass,
      ),
      value: style,
      choices: [
        PreviewChoice(
          value: LiquidGlassRenderer.author,
          label: appLocalizations.liquidGlassAuthor,
          pictogram: preview(),
        ),
        PreviewChoice(
          value: LiquidGlassRenderer.native,
          label: appLocalizations.liquidGlassNative,
          pictogram: preview(),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(liquidGlassStyle: value));
        if (value == LiquidGlassRenderer.native &&
            system.iosMajorVersion < 26) {
          unawaited(
            dialogs.showAlert(
              message: TextSpan(
                text: appLocalizations.liquidGlassNativeFallback,
              ),
            ),
          );
        }
      },
    );
  }
}

class _SidebarBlurItem extends StatelessWidget {
  const _SidebarBlurItem();

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(label: appLocalizations.sidebar, glyph: AppGlyphs.blur),
        ),
        Padding(
          padding: context.listInsets.page(top: infoSectionContentGap),
          child: generateGroup([
            ConfigToggleItem(
              title: (l) => l.backgroundBlur,
              selector: themeSettingProvider.select(
                (state) => state.sidebarBlur,
              ),
              onChanged: (ref, value) => ref
                  .read(themeSettingProvider.notifier)
                  .update((state) => state.copyWith(sidebarBlur: value)),
            ),
          ]),
        ),
      ],
    );
  }
}

class _FilledPrefixIconsItem extends StatelessWidget {
  const _FilledPrefixIconsItem();

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(
            label: appLocalizations.listIcons,
            glyph: AppGlyphs.iconTile,
          ),
        ),
        Padding(
          padding: context.listInsets.page(top: infoSectionContentGap),
          child: generateGroup([
            ConfigToggleItem(
              title: (l) => l.filledIcons,
              selector: themeSettingProvider.select(
                (state) => state.filledPrefixIcons,
              ),
              onChanged: (ref, value) => ref
                  .read(themeSettingProvider.notifier)
                  .update((state) => state.copyWith(filledPrefixIcons: value)),
            ),
          ]),
        ),
      ],
    );
  }
}

class _FontFamilyItem extends ConsumerWidget {
  const _FontFamilyItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final fontFamily = ref.watch(
      themeSettingProvider.select((state) => state.fontFamily),
    );
    final preview = Padding(
      padding: ListItem.chevronPaddingOf(
        context,
      ).copyWith(top: listRowVerticalPadding, bottom: listRowVerticalPadding),
      child: Row(
        spacing: 12,
        children: [
          Text(
            'Aa',
            style: AppTextStyle.headline
                .of(context)
                .copyWith(fontFamily: fontFamily),
          ),
          Expanded(
            child: Text(
              fontFamily ?? appLocalizations.defaultText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.subheadline
                  .of(context)
                  .copyWith(
                    fontFamily: fontFamily,
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          GlyphIcon(
            AppGlyphs.chevronForward,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
    final cardColor = context.raisedSurfaceLevel.colorOf(colorScheme);
    Widget card(VoidCallback onTap) => PressSurface(
      fill: cardColor,
      shape: AppShape.lg,
      childFills: true,
      clipsChild: true,
      onPressed: onTap,
      child: preview,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(label: appLocalizations.fontFamily, glyph: AppGlyphs.font),
        ),
        Padding(
          padding: context.listInsets.page(top: infoSectionContentGap),
          child: context.isMobileView
              ? OpenContainer<void>(
                  closedShape: AppShape.lg,
                  closedBuilder: (_, open) => card(open),
                  openBuilder: (_, _) => const FontFamilyView(),
                )
              : card(
                  () => showNestedSheet<void>(
                    context,
                    builder: (_) => const FontFamilyView(),
                  ),
                ),
        ),
      ],
    );
  }
}

class _AppIconItem extends ConsumerStatefulWidget {
  const _AppIconItem();

  @override
  ConsumerState<_AppIconItem> createState() => _AppIconItemState();
}

class _AppIconItemState extends ConsumerState<_AppIconItem> {
  String? _current;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final (ok, name) = await iosServiceChannel.alternateIconName();
    if (!mounted || !ok) {
      return;
    }
    setState(() => _current = name);
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(
            label: appLocalizations.appIcon,
            glyph: AppGlyphs.iconTile,
          ),
        ),
        Padding(
          padding: context.listInsets.page(top: infoSectionContentGap),
          child: generateGroup([
            ListItem.open(
              title: Text(appLocalizations.appIcon),
              subtitle: Text(appIconLabel(appLocalizations, _current)),
              widget: const AppIconView(),
              onChanged: (_) => unawaited(_load()),
            ),
          ]),
        ),
      ],
    );
  }
}
