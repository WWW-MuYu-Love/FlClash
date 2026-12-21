part of '../state.dart';

typedef DynamicColorSeeds = ({
  Color? lightSeed,
  Color? darkSeed,
  Color accentColor,
});

extension DynamicColorSeedsExt on DynamicColorSeeds {
  Color seedOf(Brightness brightness) =>
      switch (brightness) {
        Brightness.light => lightSeed,
        Brightness.dark => darkSeed,
      } ??
      accentColor;
}

@Riverpod(keepAlive: true)
class DynamicColor extends _$DynamicColor {
  @override
  DynamicColorSeeds build() {
    return (
      lightSeed: null,
      darkSeed: null,
      accentColor: const Color(defaultPrimaryColor),
    );
  }

  void seed({Color? lightSeed, Color? darkSeed, required Color accentColor}) {
    state = (
      lightSeed: lightSeed,
      darkSeed: darkSeed,
      accentColor: accentColor,
    );
  }
}

@riverpod
ColorScheme genColorScheme(
  Ref ref,
  Brightness brightness, {
  Color? color,
  bool ignoreConfig = false,
  bool? pureBlack,
}) {
  final themeSetting = ref.watch(
    themeSettingProvider.select(
      (state) => (
        primaryColor: state.primaryColor,
        colorStyle: state.colorStyle,
        pureBlack: state.pureBlack,
      ),
    ),
  );
  final dynamicColor = ref.watch(dynamicColorProvider);
  final Color seedColor;
  if (color == null &&
      (ignoreConfig == true || themeSetting.primaryColor == null)) {
    seedColor = dynamicColor.seedOf(brightness);
  } else {
    seedColor = color ?? Color(themeSetting.primaryColor!);
  }
  return _cachedColorScheme(
    seedColor,
    brightness,
    themeSetting.colorStyle,
    pureBlack ?? themeSetting.pureBlack,
  );
}

const _maxCachedColorSchemes = 64;

final _colorSchemes = <(Color, Brightness, ColorStyle, bool), ColorScheme>{};

ColorScheme _cachedColorScheme(
  Color seedColor,
  Brightness brightness,
  ColorStyle style,
  bool pureBlack,
) {
  final key = (seedColor, brightness, style, pureBlack);
  final colorScheme =
      _colorSchemes.remove(key) ??
      _formalSurfaces(
        seededColorScheme(
          seedColor: seedColor,
          brightness: brightness,
          style: style,
        ),
      ).toPureBlack(pureBlack);
  _colorSchemes[key] = colorScheme;
  if (_colorSchemes.length > _maxCachedColorSchemes) {
    _colorSchemes.remove(_colorSchemes.keys.first);
  }
  return colorScheme;
}

typedef WindowBlurRequest = ({bool enabled, Brightness brightness, Color tint});

@riverpod
WindowBlurRequest windowBlurRequest(Ref ref) {
  final enabled = ref.watch(
    themeSettingProvider.select((state) => state.sidebarBlur),
  );
  final brightness = ref.watch(currentBrightnessProvider);
  final colorScheme = ref.watch(genColorSchemeProvider(brightness));
  return (
    enabled: enabled,
    brightness: brightness,
    tint: colorScheme.surfaceContainer,
  );
}

@riverpod
Brightness currentBrightness(Ref ref) {
  final themeMode = ref.watch(
    themeSettingProvider.select((state) => state.themeMode),
  );
  final systemBrightness = ref.watch(systemBrightnessProvider);
  return switch (themeMode) {
    ThemeMode.system => systemBrightness,
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
  };
}

/// The formal release's card colors: neutral blue-grey surfaces under any
/// theme seed, so cards stay white in light mode instead of taking the
/// seed's tint. Primary and its containers keep the seed.
ColorScheme _formalSurfaces(ColorScheme scheme) =>
    scheme.brightness == Brightness.light
    ? scheme.copyWith(
        surface: const Color(0xFFF7F9FC),
        surfaceBright: const Color(0xFFFFFFFF),
        surfaceContainerLowest: const Color(0xFFFFFFFF),
        surfaceContainerLow: const Color(0xFFF5F8FB),
        surfaceContainer: const Color(0xFFEEF2F7),
        surfaceContainerHigh: const Color(0xFFE6ECF3),
        surfaceContainerHighest: const Color(0xFFDDE5EE),
        onSurface: const Color(0xFF17202B),
        onSurfaceVariant: const Color(0xFF5B6B7C),
        outline: const Color(0xFF8A99AB),
        outlineVariant: const Color(0xFFC9D4E0),
      )
    : scheme.copyWith(
        surface: const Color(0xFF0D1117),
        surfaceBright: const Color(0xFF232B36),
        surfaceContainerLowest: const Color(0xFF090C10),
        surfaceContainerLow: const Color(0xFF12171F),
        surfaceContainer: const Color(0xFF171D26),
        surfaceContainerHigh: const Color(0xFF1F2733),
        surfaceContainerHighest: const Color(0xFF28323F),
        onSurface: const Color(0xFFE6EDF3),
        onSurfaceVariant: const Color(0xFF9FB0C1),
        outline: const Color(0xFF6B7B8D),
        outlineVariant: const Color(0xFF33404F),
      );
