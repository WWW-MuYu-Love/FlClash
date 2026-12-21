import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/plugins/ios_service.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One selectable home-screen icon; a null name is the primary icon.
class AppIconOption {
  const AppIconOption(this.name, this.asset);

  final String? name;
  final String asset;

  String label(AppLocalizations appLocalizations) =>
      switch (name?.endsWith('Dark') ?? false
      ? name!.substring(0, name!.length - 4)
      : name) {
        'AppIconDark' => appLocalizations.dark,
        'AppIconPurple' => appLocalizations.appIconPurple,
        'AppIconBlue' => appLocalizations.appIconBlue,
        'AppIconMono' => appLocalizations.appIconMono,
        'AppIconThemeLightPink' => appLocalizations.appIconLightPink,
        'AppIconThemeBlue' => appLocalizations.appIconBlue,
        'AppIconThemeRed' => appLocalizations.appIconRed,
        'AppIconThemePink' => appLocalizations.appIconPink,
        'AppIconThemeOrange' => appLocalizations.appIconOrange,
        'AppIconThemeYellow' => appLocalizations.appIconYellow,
        'AppIconThemeGreen' => appLocalizations.appIconGreen,
        'AppIconThemeMagenta' => appLocalizations.appIconMagenta,
        'AppIconThemeGray' => appLocalizations.appIconGray,
        _ => appLocalizations.defaultText,
      };
}

const appIconOptions = [
  AppIconOption(null, 'AppIcon'),
  AppIconOption('AppIconDark', 'AppIconDark'),
  AppIconOption('AppIconPurple', 'AppIconPurple'),
  AppIconOption('AppIconBlue', 'AppIconBlue'),
  AppIconOption('AppIconMono', 'AppIconMono'),
];

/// Theme-page colors, one pre-rendered icon each.
const appIconThemeOptions = [
  AppIconOption('AppIconThemeLightPink', 'AppIconThemeLightPink'),
  AppIconOption('AppIconThemeBlue', 'AppIconThemeBlue'),
  AppIconOption('AppIconThemeRed', 'AppIconThemeRed'),
  AppIconOption('AppIconThemePink', 'AppIconThemePink'),
  AppIconOption('AppIconThemeOrange', 'AppIconThemeOrange'),
  AppIconOption('AppIconThemeYellow', 'AppIconThemeYellow'),
  AppIconOption('AppIconThemeGreen', 'AppIconThemeGreen'),
  AppIconOption('AppIconThemeMagenta', 'AppIconThemeMagenta'),
  AppIconOption('AppIconThemeGray', 'AppIconThemeGray'),
];

/// The same theme colors on a black plate.
const appIconThemeDarkOptions = [
  AppIconOption('AppIconThemeLightPinkDark', 'AppIconThemeLightPinkDark'),
  AppIconOption('AppIconThemeBlueDark', 'AppIconThemeBlueDark'),
  AppIconOption('AppIconThemeRedDark', 'AppIconThemeRedDark'),
  AppIconOption('AppIconThemePinkDark', 'AppIconThemePinkDark'),
  AppIconOption('AppIconThemeOrangeDark', 'AppIconThemeOrangeDark'),
  AppIconOption('AppIconThemeYellowDark', 'AppIconThemeYellowDark'),
  AppIconOption('AppIconThemeGreenDark', 'AppIconThemeGreenDark'),
  AppIconOption('AppIconThemeMagentaDark', 'AppIconThemeMagentaDark'),
  AppIconOption('AppIconThemeGrayDark', 'AppIconThemeGrayDark'),
];

String appIconLabel(AppLocalizations appLocalizations, String? name) {
  for (final option in [
    ...appIconOptions,
    ...appIconThemeOptions,
    ...appIconThemeDarkOptions,
  ]) {
    if (option.name == name) {
      return option.label(appLocalizations);
    }
  }
  return appLocalizations.defaultText;
}

class AppIconView extends ConsumerStatefulWidget {
  const AppIconView({super.key});

  @override
  ConsumerState<AppIconView> createState() => _AppIconViewState();
}

class _AppIconViewState extends ConsumerState<AppIconView> {
  // _loaded tells "not asked yet" apart from the primary icon (null).
  String? _current;
  var _loaded = false;
  var _switching = false;

  // Which theme color the light/dark previews show; follows the applied
  // icon, and moves ahead of it while a swatch tap is being applied.
  var _previewIndex = 0;

  int? get _themeIndex {
    if (!_loaded) {
      return null;
    }
    if (_current == null) {
      return 0;
    }
    for (var i = 0; i < appIconThemeOptions.length; i++) {
      if (appIconThemeOptions[i].name == _current ||
          appIconThemeDarkOptions[i].name == _current) {
        return i;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final (ok, name) = await iosServiceChannel.alternateIconName();
    if (!mounted) {
      return;
    }
    setState(() {
      _loaded = true;
      _current = ok ? name : null;
      _previewIndex = _themeIndex ?? _previewIndex;
    });
  }

  Future<void> _select(AppIconOption option) async {
    await _selectName(option.name);
  }

  Future<void> _selectTheme(int index) async {
    final previous = _previewIndex;
    setState(() {
      _previewIndex = index;
    });
    final follow = ref.read(themeSettingProvider).appIconFollowAppearance;
    final dark = follow
        ? context.colorScheme.brightness == Brightness.dark
        : (_current?.endsWith('Dark') ?? false);
    final name = dark
        ? appIconThemeDarkOptions[index].name
        : appIconThemeOptions[index].name;
    if (!await _selectName(name) && mounted) {
      setState(() {
        _previewIndex = previous;
      });
    }
  }

  Future<bool> _selectName(String? name) async {
    if (_loaded && name == _current) {
      return true;
    }
    if (_switching) {
      return false;
    }
    _switching = true;
    final error = await iosServiceChannel.setAlternateIcon(name);
    _switching = false;
    if (!mounted) {
      return error == null;
    }
    if (error != null) {
      dialogs.showBanner(
        '${currentAppLocalizations.appIconChangeFailed} ($error)',
        level: BannerLevel.error,
      );
      return false;
    }
    Haptics.toggle();
    setState(() {
      _loaded = true;
      _current = name;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    return BaseScaffold(
      title: appLocalizations.appIcon,
      body: ListView(
        padding: EdgeInsets.only(
          top: context.appBarInset,
          bottom: 32 + context.bottomInset,
        ),
        children: [
          Padding(
            padding: context.listInsets.page(),
            child: generateGroup([
              ConfigToggleItem(
                title: (l) => l.appIconFollowAppearance,
                selector: themeSettingProvider.select(
                  (state) => state.appIconFollowAppearance,
                ),
                onChanged: (ref, value) => ref
                    .read(themeSettingProvider.notifier)
                    .update(
                      (state) => state.copyWith(appIconFollowAppearance: value),
                    ),
              ),
            ]),
          ),
          Padding(
            padding: context.listInsets.page(top: 8),
            child: Text(
              appLocalizations.appIconFollowAppearanceDesc,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
          _sectionTitle(context, appLocalizations.appIconThemeColor),
          _themePicker(context),
          _sectionTitle(context, appLocalizations.other),
          _grid(context, appIconOptions),
          Padding(
            padding: context.listInsets.page(top: 20),
            child: Text(
              appLocalizations.appIconDesc,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

extension on _AppIconViewState {
  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: context.listInsets.page(top: 28),
      child: Text(title, style: AppTextStyle.headline.of(context)),
    );
  }

  Widget _themePicker(BuildContext context) {
    final colorScheme = context.colorScheme;
    final level = context.raisedSurfaceLevel;
    return Padding(
      padding: context.listInsets.page(top: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        decoration: ShapeDecoration(
          color: level.colorOf(colorScheme),
          shape: AppShape.xl,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _IconPreview(
                  asset: appIconThemeOptions[_previewIndex].asset,
                ),
                const SizedBox(width: 28),
                _IconPreview(
                  asset: appIconThemeDarkOptions[_previewIndex].asset,
                ),
              ],
            ),
            const SizedBox(height: 28),
            LayoutBuilder(
              builder: (_, constraints) {
                final cell = constraints.maxWidth / defaultPrimaryColors.length;
                return Row(
                  children: [
                    for (var i = 0; i < defaultPrimaryColors.length; i++)
                      _ThemeSwatch(
                        color: Color(defaultPrimaryColors[i]),
                        size: cell,
                        selected: _loaded && _themeIndex == i,
                        onTap: () => unawaited(_selectTheme(i)),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _grid(BuildContext context, List<AppIconOption> options) {
    return Padding(
      padding: context.listInsets.page(top: 12),
      child: Wrap(
        spacing: 20,
        runSpacing: 24,
        children: [
          for (final option in options)
            _AppIconChoice(
              option: option,
              selected: _loaded && option.name == _current,
              onTap: () => unawaited(_select(option)),
            ),
        ],
      ),
    );
  }
}

class _AppIconChoice extends StatelessWidget {
  const _AppIconChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AppIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return PressSurface(
      fill: colorScheme.surface,
      shape: AppShape.lg,
      onPressed: onTap,
      child: SizedBox(
        width: 84,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: ShapeDecoration(
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(19),
                  side: selected
                      ? BorderSide(color: colorScheme.primary, width: 2.5)
                      : BorderSide.none,
                ),
              ),
              child: ClipRSuperellipse(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/${option.asset}.png',
                  width: 72,
                  height: 72,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              option.label(context.appLocalizations),
              style: AppTextStyle.subheadline.of(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconPreview extends StatelessWidget {
  const _IconPreview({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        shadows: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(20),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: Image.asset(
            'assets/images/$asset.png',
            key: ValueKey(asset),
            width: 88,
            height: 88,
          ),
        ),
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    required this.color,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dot = size * 32 / 44;
    final check = color.computeLuminance() > 0.5
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
    return SizedBox.square(
      dimension: size,
      child: PressSurface(
        fill: const Color(0x00000000),
        shape: AppShape.circle,
        ringStandsOff: selected,
        selected: selected,
        childFills: true,
        onPressed: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedOpacity(
              opacity: selected ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: AppShape.circle.copyWith(
                    side: BorderSide(color: color, width: 2.5),
                  ),
                ),
                child: const SizedBox.expand(),
              ),
            ),
            SizedBox.square(
              dimension: dot,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: color,
                  shape: AppShape.circle,
                ),
              ),
            ),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              child: GlyphIcon(
                AppGlyphs.check,
                size: 16,
                fill: 1,
                color: check,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
