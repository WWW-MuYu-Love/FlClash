import 'package:fl_clash/common/system.dart';
import 'package:flutter/services.dart';

/// Mirrors the iOS haptic-feedback setting; AppStateManager syncs it.
abstract final class Haptics {
  static bool enabled = true;

  static bool get _gated => system.isIOS && !enabled;

  static void selectionClick() {
    if (_gated) {
      return;
    }
    HapticFeedback.selectionClick();
  }

  static void toggle() {
    if (!system.isIOS || _gated) {
      return;
    }
    HapticFeedback.selectionClick();
  }

  static void impact() {
    if (!system.isIOS || _gated) {
      return;
    }
    HapticFeedback.mediumImpact();
  }
}
