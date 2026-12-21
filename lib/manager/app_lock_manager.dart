import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/plugins/ios_service.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The iOS Face ID lock: covers the interface whenever the app leaves
/// the foreground, prompts on return after the grace window, and
/// never touches the tunnel.
class AppLockManager extends ConsumerStatefulWidget {
  const AppLockManager({super.key, required this.child});

  final Widget child;

  static const _grace = Duration(seconds: 30);

  // The settings toggle authenticates with the lock already on.
  static var _suppressCover = false;

  static void beginToggleAuthentication() {
    _suppressCover = true;
  }

  static void endToggleAuthentication() {
    _suppressCover = false;
  }

  @override
  ConsumerState<AppLockManager> createState() => _AppLockManagerState();
}

class _AppLockManagerState extends ConsumerState<AppLockManager>
    with WidgetsBindingObserver {
  // A cold start begins covered; no interface flash before the prompt.
  late var _covered = _enabled;
  late var _locked = _enabled;
  var _authenticating = false;
  DateTime? _leftAt;

  bool get _enabled =>
      system.isIOS && ref.read(appSettingProvider).faceIdLock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_authenticate());
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_enabled || _authenticating || AppLockManager._suppressCover) {
      return;
    }
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _leftAt ??= DateTime.now();
        if (!_covered) {
          setState(() => _covered = true);
        }
      case AppLifecycleState.resumed:
        final leftAt = _leftAt;
        _leftAt = null;
        if (!_covered) {
          return;
        }
        final away = leftAt == null
            ? AppLockManager._grace
            : DateTime.now().difference(leftAt);
        if (!_locked && away < AppLockManager._grace) {
          setState(() => _covered = false);
        } else {
          _locked = true;
          unawaited(_authenticate());
        }
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _authenticate() async {
    if (_authenticating || !_enabled) {
      return;
    }
    _authenticating = true;
    final ok = await iosServiceChannel.authenticate(
      currentAppLocalizations.faceIdUnlockReason,
    );
    _authenticating = false;
    if (!mounted) {
      return;
    }
    if (ok) {
      setState(() {
        _covered = false;
        _locked = false;
        _leftAt = null;
      });
    } else if (!_covered) {
      setState(() => _covered = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = system.isIOS &&
        ref.watch(appSettingProvider.select((state) => state.faceIdLock));
    final showCover = enabled && _covered;
    return Stack(
      children: [
        ExcludeSemantics(
          excluding: showCover,
          child: IgnorePointer(ignoring: showCover, child: widget.child),
        ),
        if (showCover)
          Positioned.fill(
            child: ColoredBox(
              color: context.colorScheme.surface,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlyphIcon(
                      AppGlyphs.lock,
                      size: 48,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.appLocalizations.appLocked,
                      style: AppTextStyle.title3.of(context),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => unawaited(_authenticate()),
                      child: Text(context.appLocalizations.unlock),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
