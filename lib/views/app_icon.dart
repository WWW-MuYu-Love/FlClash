import 'dart:async';

import 'package:fl_clash/common/alternate_app_icon.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The picker's words. They are not in the arb files yet, so the page
/// carries the Chinese and English texts and picks by locale; moving
/// them into `arb/` and regenerating l10n replaces this class.
class AppIconTexts {
  const AppIconTexts(this._zh);

  factory AppIconTexts.of(BuildContext context) =>
      AppIconTexts(context.appLocalizations.localeName.startsWith('zh'));

  final bool _zh;

  String get title => _zh ? 'App 图标' : 'App icon';
  String get themeColor => _zh ? '主题色' : 'Theme colors';
  String get followAppearance =>
      _zh ? '自动深浅色跟随主题' : 'Follow light/dark appearance';
  String get followAppearanceDesc => _zh
      ? '主题色或深浅外观切换时图标自动跟随。系统会弹一次图标已更改提示。'
      : 'The icon follows theme color and light/dark changes. '
            'iOS shows an icon-changed alert each time.';
  String get light => _zh ? '浅色' : 'Light';
  String get loading => _zh ? '读取中…' : 'Loading…';
  String get loadFailed => _zh ? '读取当前图标失败' : "Couldn't read the current icon";
  String get retry => _zh ? '重试' : 'Retry';
  String get desc => _zh
      ? '更换后主屏幕图标立即更新。重签或重装后若备用图标丢失，回到这里重新选择即可。'
      : 'The home screen icon updates right away. If an alternate icon '
            'is lost after re-signing or reinstalling, pick it here again.';
  String get changeFailed =>
      _zh ? '更换图标失败，请重试。' : 'Failed to change the icon. Please try again.';
  String get defaultText => _zh ? '默认' : 'Default';
  String get dark => _zh ? '深色' : 'Dark';
  String get purple => _zh ? '紫色' : 'Purple';
  String get blue => _zh ? '蓝色' : 'Blue';
  String get lightPink => _zh ? '粉色' : 'Pink';
  String get peach => _zh ? '蜜桃粉' : 'Peach';
  String get red => _zh ? '红色' : 'Red';
  String get pink => _zh ? '粉红' : 'Rose';
  String get orange => _zh ? '橙色' : 'Orange';
  String get yellow => _zh ? '黄色' : 'Yellow';
  String get green => _zh ? '绿色' : 'Green';
  String get magenta => _zh ? '品红' : 'Magenta';
  String get gray => _zh ? '灰色' : 'Gray';
  String get mono => _zh ? '黑白' : 'Mono';
}

/// One selectable home-screen icon; a null name is the primary icon.
class AppIconOption {
  const AppIconOption(this.name, this.asset);

  final String? name;
  final String asset;

  String label(AppIconTexts texts) {
    final name = this.name;
    if (name == null) {
      return texts.defaultText;
    }
    // Only the theme set marks its black plate with a Dark suffix; the
    // AppIconDark is a name of its own, not the default in dark.
    final darkPlate = name.startsWith('AppIconTheme') && name.endsWith('Dark');
    final base = darkPlate ? name.substring(0, name.length - 4) : name;
    final text = switch (base) {
      'AppIconDark' => texts.dark,
      'AppIconPurple' => texts.purple,
      'AppIconBlue' => texts.blue,
      'AppIconMono' => texts.mono,
      'AppIconThemePeach' => texts.peach,
      'AppIconThemeLightPink' => texts.lightPink,
      'AppIconThemeBlue' => texts.blue,
      'AppIconThemeRed' => texts.red,
      'AppIconThemePink' => texts.pink,
      'AppIconThemeOrange' => texts.orange,
      'AppIconThemeYellow' => texts.yellow,
      'AppIconThemeGreen' => texts.green,
      'AppIconThemeMagenta' => texts.magenta,
      'AppIconThemeGray' => texts.gray,
      _ => name,
    };
    return darkPlate ? '$text · ${texts.dark}' : text;
  }
}

const appIconOptions = [
  AppIconOption(null, 'AppIcon'),
  AppIconOption('AppIconDark', 'AppIconDark'),
  AppIconOption('AppIconPurple', 'AppIconPurple'),
  AppIconOption('AppIconBlue', 'AppIconBlue'),
  AppIconOption('AppIconMono', 'AppIconMono'),
];

/// Theme-page colors, one pre-rendered icon each, in
/// [AlternateAppIcon.themeColors] order.
const appIconThemeOptions = [
  AppIconOption('AppIconThemePeach', 'AppIconThemePeach'),
  AppIconOption('AppIconThemeLightPink', 'AppIconThemeLightPink'),
  AppIconOption('AppIconThemeRed', 'AppIconThemeRed'),
  AppIconOption('AppIconThemeBlue', 'AppIconThemeBlue'),
  AppIconOption('AppIconThemeMagenta', 'AppIconThemeMagenta'),
  AppIconOption('AppIconThemePink', 'AppIconThemePink'),
  AppIconOption('AppIconThemeOrange', 'AppIconThemeOrange'),
  AppIconOption('AppIconThemeYellow', 'AppIconThemeYellow'),
  AppIconOption('AppIconThemeGreen', 'AppIconThemeGreen'),
  AppIconOption('AppIconThemeGray', 'AppIconThemeGray'),
];

/// The same theme colors on a black plate.
const appIconThemeDarkOptions = [
  AppIconOption('AppIconThemePeachDark', 'AppIconThemePeachDark'),
  AppIconOption('AppIconThemeLightPinkDark', 'AppIconThemeLightPinkDark'),
  AppIconOption('AppIconThemeRedDark', 'AppIconThemeRedDark'),
  AppIconOption('AppIconThemeBlueDark', 'AppIconThemeBlueDark'),
  AppIconOption('AppIconThemeMagentaDark', 'AppIconThemeMagentaDark'),
  AppIconOption('AppIconThemePinkDark', 'AppIconThemePinkDark'),
  AppIconOption('AppIconThemeOrangeDark', 'AppIconThemeOrangeDark'),
  AppIconOption('AppIconThemeYellowDark', 'AppIconThemeYellowDark'),
  AppIconOption('AppIconThemeGreenDark', 'AppIconThemeGreenDark'),
  AppIconOption('AppIconThemeGrayDark', 'AppIconThemeGrayDark'),
];

String appIconLabel(AppIconTexts texts, String? name) {
  for (final option in [
    ...appIconOptions,
    ...appIconThemeOptions,
    ...appIconThemeDarkOptions,
  ]) {
    if (option.name == name) {
      return option.label(texts);
    }
  }
  // An icon this build does not know is named as it is, not as the default.
  return name ?? texts.defaultText;
}

/// Whether the theme preview [name] is the icon in use. The primary icon
/// (a null [current]) is the peach plate with a dark appearance
/// variant, so its preview for the current [brightness] is the one in use.
/// Nothing is marked while the current icon is unknown ([known] false).
bool appIconPreviewSelected({
  required bool known,
  required String? current,
  required String name,
  required Brightness brightness,
}) {
  if (!known) {
    return false;
  }
  if (current != null) {
    return current == name;
  }
  return brightness == Brightness.dark
      ? name == 'AppIconThemePeachDark'
      : name == 'AppIconThemePeach';
}

/// The settings row that opens [AppIconView], subtitled with the icon
/// in use. iOS only; callers gate on `system.isIOS`.
class AppIconItem extends StatefulWidget {
  const AppIconItem({super.key});

  @override
  State<AppIconItem> createState() => _AppIconItemState();
}

class _AppIconItemState extends State<AppIconItem> {
  String? _current;
  var _loaded = false;
  var _loadFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final (ok, name) = await alternateAppIcon.alternateIconName();
    if (!mounted) {
      return;
    }
    setState(() {
      _loaded = true;
      _loadFailed = !ok;
      if (ok) {
        _current = name;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppIconTexts.of(context);
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.iconTile),
      title: Text(texts.title),
      subtitle: Text(
        !_loaded
            ? texts.loading
            : _loadFailed
            ? texts.loadFailed
            : appIconLabel(texts, _current),
      ),
      widget: const AppIconView(),
      onChanged: (_) => unawaited(_load()),
    );
  }
}

class AppIconView extends ConsumerStatefulWidget {
  const AppIconView({super.key});

  @override
  ConsumerState<AppIconView> createState() => _AppIconViewState();
}

class _AppIconViewState extends ConsumerState<AppIconView> {
  // _loaded tells "not asked yet" apart from the primary icon (null), and
  // _loadFailed keeps a failed read from posing as the primary icon.
  String? _current;
  var _loaded = false;
  var _loadFailed = false;
  var _switching = false;

  bool get _known => _loaded && !_loadFailed;

  // Which theme color the light/dark previews show. It starts on the
  // icon in use, and picking a swatch or a preview applies that icon,
  // so the selection is still there on the next visit.
  var _previewIndex = 0;

  int? get _themeIndex {
    if (!_known) {
      return null;
    }
    if (_current == null) {
      // The primary icon is the peach, first in the list.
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
    final (ok, name) = await alternateAppIcon.alternateIconName();
    if (!mounted) {
      return;
    }
    setState(() {
      _loaded = true;
      _loadFailed = !ok;
      if (ok) {
        _current = name;
      }
      _previewIndex = _themeIndex ?? _previewIndex;
    });
  }

  Future<void> _selectTheme(int index) async {
    final previous = _previewIndex;
    setState(() {
      _previewIndex = index;
    });
    final applied = await _selectPreview(
      context.colorScheme.brightness == Brightness.dark,
    );
    if (!applied && mounted) {
      setState(() {
        _previewIndex = _themeIndex ?? previous;
      });
    }
  }

  Future<bool> _selectPreview(bool dark) async {
    if (ref.read(themeSettingProvider).appIconFollowAppearance) {
      ref
          .read(themeSettingProvider.notifier)
          .update((state) => state.copyWith(appIconFollowAppearance: false));
    }
    // The peach preview is the primary icon itself, so picking it
    // returns to the primary icon instead of setting its alternate twin.
    if (!dark && _previewIndex == 0) {
      return _selectName(null);
    }
    return _selectName(
      dark
          ? appIconThemeDarkOptions[_previewIndex].name
          : appIconThemeOptions[_previewIndex].name,
    );
  }

  Future<bool> _selectName(String? name) async {
    if (_known && name == _current) {
      return true;
    }
    if (_switching) {
      return false;
    }
    _switching = true;
    final error = await alternateAppIcon.setAlternateIcon(name);
    _switching = false;
    if (!mounted) {
      return error == null;
    }
    if (error != null) {
      dialogs.showBanner(
        '${AppIconTexts.of(context).changeFailed} ($error)',
        level: BannerLevel.error,
      );
      return false;
    }
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _loaded = true;
      _loadFailed = false;
      _current = name;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppIconTexts.of(context);
    final colorScheme = context.colorScheme;
    return BaseScaffold(
      title: texts.title,
      body: ListView(
        padding: EdgeInsets.only(
          top: context.appBarInset,
          bottom: 32 + context.bottomInset,
        ),
        children: [
          Padding(
            padding: context.listInsets.page(top: 20),
            child: generateGroup([
              ListItem.toggle(
                title: Text(texts.followAppearance),
                value: ref.watch(
                  themeSettingProvider.select(
                    (state) => state.appIconFollowAppearance,
                  ),
                ),
                onChanged: (value) => ref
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
              texts.followAppearanceDesc,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
          if (_loadFailed) ...[
            Padding(
              padding: context.listInsets.page(top: 20),
              child: generateGroup([
                ListItem(
                  title: Text(texts.loadFailed),
                  trailing: Text(texts.retry),
                  onTap: () => unawaited(_load()),
                ),
              ]),
            ),
          ],
          _sectionTitle(context, texts.themeColor),
          _themePicker(context),
          Padding(
            padding: context.listInsets.page(top: 20),
            child: Text(
              texts.desc,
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
                _captionedPreview(
                  context,
                  option: appIconThemeOptions[_previewIndex],
                  caption: AppIconTexts.of(context).light,
                  onTap: () => unawaited(_selectPreview(false)),
                ),
                const SizedBox(width: 28),
                _captionedPreview(
                  context,
                  option: appIconThemeDarkOptions[_previewIndex],
                  caption: AppIconTexts.of(context).dark,
                  onTap: () => unawaited(_selectPreview(true)),
                ),
              ],
            ),
            const SizedBox(height: 28),
            LayoutBuilder(
              builder: (_, constraints) {
                final cell =
                    constraints.maxWidth / AlternateAppIcon.themeColors.length;
                return Row(
                  children: [
                    for (
                      var i = 0;
                      i < AlternateAppIcon.themeColors.length;
                      i++
                    )
                      _ThemeSwatch(
                        color: Color(AlternateAppIcon.themeColors[i]),
                        size: cell,
                        selected: _previewIndex == i,
                        isDefault:
                            AlternateAppIcon.themeColors[i] ==
                            defaultPrimaryColor,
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

  Widget _captionedPreview(
    BuildContext context, {
    required AppIconOption option,
    required String caption,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _IconPreview(
          asset: option.asset,
          selected: appIconPreviewSelected(
            known: _known,
            current: _current,
            name: option.name!,
            brightness: context.colorScheme.brightness,
          ),
          onTap: onTap,
        ),
        const SizedBox(height: 8),
        Text(
          caption,
          style: AppTextStyle.footnote
              .of(context)
              .copyWith(color: context.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _IconPreview extends StatelessWidget {
  const _IconPreview({
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final String asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressSurface(
      fill: const Color(0x00000000),
      shape: AppShape.all(23),
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: ShapeDecoration(
          shape: AppShape.all(23).copyWith(
            side: selected
                ? BorderSide(color: context.colorScheme.primary, width: 2.5)
                : BorderSide.none,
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
          borderRadius: AppRadius.all(20),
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
    this.isDefault = false,
  });

  final Color color;
  final double size;
  final bool selected;
  final VoidCallback onTap;
  final bool isDefault;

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
            if (isDefault)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  padding: const EdgeInsets.all(2),
                  decoration: ShapeDecoration(
                    color: context.surfaceLevel.colorOf(context.colorScheme),
                    shape: AppShape.circle,
                  ),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: context.raisedSurfaceLevel.colorOf(
                        context.colorScheme,
                      ),
                      shape: AppShape.circle,
                    ),
                    child: Center(
                      child: GlyphIcon(
                        AppGlyphs.pin,
                        size: 9,
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
