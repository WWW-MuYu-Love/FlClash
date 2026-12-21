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
    });
  }

  Future<void> _select(AppIconOption option) => _selectName(option.name);

  Future<void> _selectName(String? name) async {
    if (_switching || (_loaded && name == _current)) {
      return;
    }
    _switching = true;
    final error = await iosServiceChannel.setAlternateIcon(name);
    _switching = false;
    if (!mounted) {
      return;
    }
    if (error != null) {
      dialogs.showBanner(
        '${currentAppLocalizations.appIconChangeFailed} ($error)',
        level: BannerLevel.error,
      );
      return;
    }
    Haptics.toggle();
    setState(() {
      _loaded = true;
      _current = name;
    });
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
          _sectionTitle(context, appLocalizations.light),
          _grid(context, [...appIconOptions, ...appIconThemeOptions]),
          _sectionTitle(context, appLocalizations.dark),
          _grid(context, appIconThemeDarkOptions),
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
            Stack(
              clipBehavior: Clip.none,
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
                if (selected)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: GlyphIcon(
                      AppGlyphs.checkCircle,
                      size: 24,
                      color: colorScheme.primary,
                      fill: 1,
                    ),
                  ),
              ],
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
