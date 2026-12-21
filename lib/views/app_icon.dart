import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/plugins/ios_service.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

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

String appIconLabel(AppLocalizations appLocalizations, String? name) {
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

  Future<void> _select(AppIconOption option) async {
    if (_switching || (_loaded && option.name == _current)) {
      return;
    }
    _switching = true;
    final error = await iosServiceChannel.setAlternateIcon(option.name);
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
      _current = option.name;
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
            padding: context.listInsets.page(top: 24),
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
    final appLocalizations = context.appLocalizations;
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
              option.label(appLocalizations),
              style: AppTextStyle.subheadline.of(context),
            ),
          ],
        ),
      ),
    );
  }
}
