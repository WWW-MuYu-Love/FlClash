import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/plugins/ios_service.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

import 'theme_color.dart';

/// One selectable home-screen icon; a null name is the primary icon.
class AppIconOption {
  const AppIconOption(this.name, this.asset);

  final String? name;
  final String asset;

  String label(AppLocalizations appLocalizations) => switch (name) {
    'AppIconDark' => appLocalizations.dark,
    'AppIconPurple' => appLocalizations.appIconPurple,
    'AppIconBlue' => appLocalizations.appIconBlue,
    'AppIconMono' => appLocalizations.appIconMono,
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
/// Rendered by tool/generate_ios_app_icons.py.
const appIconThemeOptions = [
  (0xFFFFB1E8, 'AppIconThemeLightPink'),
  (0xFF007AFF, 'AppIconThemeBlue'),
  (0xFFF44847, 'AppIconThemeRed'),
  (0xFFFF2D55, 'AppIconThemePink'),
  (0xFFFF8D28, 'AppIconThemeOrange'),
  (0xFFFFCC00, 'AppIconThemeYellow'),
  (0xFF34C759, 'AppIconThemeGreen'),
  (0xFFCB30E0, 'AppIconThemeMagenta'),
  (0xFF8E8E93, 'AppIconThemeGray'),
];

/// Nearest pre-rendered hue icon for a custom color; grays use the gray icon.
String appIconNameForColor(int color) {
  final hsv = HSVColor.fromColor(Color(color));
  if (hsv.saturation < 0.12) {
    return 'AppIconThemeGray';
  }
  final hue = (hsv.hue / 10).round() * 10 % 360;
  return 'AppIconHue${hue.toString().padLeft(3, '0')}';
}

String appIconLabel(AppLocalizations appLocalizations, String? name) {
  if (name == 'AppIconThemeLightPink') {
    return appLocalizations.appIconThemeColor;
  }
  for (final option in appIconOptions) {
    if (option.name == name) {
      return option.label(appLocalizations);
    }
  }
  return appLocalizations.defaultText;
}

class AppIconView extends StatefulWidget {
  const AppIconView({super.key});

  @override
  State<AppIconView> createState() => _AppIconViewState();
}

class _AppIconViewState extends State<AppIconView> {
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
            child: Wrap(
              spacing: 20,
              runSpacing: 24,
              children: [
                for (final option in appIconOptions)
                  _AppIconChoice(
                    option: option,
                    selected: _loaded && option.name == _current,
                    onTap: () => unawaited(_select(option)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: context.listInsets.page(top: 28),
            child: Text(
              appLocalizations.appIconThemeColor,
              style: AppTextStyle.headline.of(context),
            ),
          ),
          Padding(
            padding: context.listInsets.page(top: 12),
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final (color, name) in appIconThemeOptions)
                  _AppIconColorDot(
                    color: Color(color),
                    selected: _loaded && name == _current,
                    onTap: () => unawaited(_selectName(name)),
                  ),
                _AppIconCustomEntry(
                  selected:
                      _loaded && (_current?.startsWith('AppIconHue') ?? false),
                  onTap: () => showCustomColorSheet(
                    context,
                    colorScheme.primary,
                    (color) =>
                        unawaited(_selectName(appIconNameForColor(color))),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: context.listInsets.page(top: 16),
            child: Text(
              appLocalizations.appIconCustomDesc,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
          Padding(
            padding: context.listInsets.page(top: 12),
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


class _AppIconColorDot extends StatelessWidget {
  const _AppIconColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final check = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.circle,
      ringStandsOff: selected,
      selected: selected,
      childFills: true,
      onPressed: onTap,
      child: SizedBox.square(
        dimension: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (selected)
              DecoratedBox(
                decoration: ShapeDecoration(
                  shape: AppShape.circle.copyWith(
                    side: BorderSide(color: color, width: 2.5),
                  ),
                ),
                child: const SizedBox.expand(),
              ),
            SizedBox.square(
              dimension: 32,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: color,
                  shape: AppShape.circle,
                ),
              ),
            ),
            if (selected)
              GlyphIcon(AppGlyphs.check, size: 18, fill: 1, color: check),
          ],
        ),
      ),
    );
  }
}

class _AppIconCustomEntry extends StatelessWidget {
  const _AppIconCustomEntry({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return PressSurface(
      fill: colorScheme.surface,
      shape: AppShape.circle,
      selected: selected,
      onPressed: onTap,
      child: SizedBox.square(
        dimension: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GlyphIcon(
              AppGlyphs.palette,
              size: 22,
              color: colorScheme.onSurfaceVariant,
            ),
            if (selected)
              Positioned(
                top: 2,
                right: 2,
                child: GlyphIcon(
                  AppGlyphs.checkCircle,
                  size: 16,
                  color: colorScheme.primary,
                  fill: 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
