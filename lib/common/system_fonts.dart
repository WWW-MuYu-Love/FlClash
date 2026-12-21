import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/ios_service.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:native/native.dart' as native;

import 'print.dart';
import 'system.dart';

@visibleForTesting
Future<List<String>> Function() systemFontFamiliesReader =
    native.systemFontFamilies;

/// The font families the engine resolves by name on this host, sorted for the
/// picker. iOS asks UIFont through the service channel; an empty answer
/// leaves only the default font.
Future<List<String>> loadSystemFontFamilies() async {
  try {
    if (system.isIOS) {
      final families = await iosServiceChannel.listFontFamilies();
      return families.toSet().toList()..sort();
    }
    return await systemFontFamiliesReader();
  } catch (e) {
    commonPrint.log('loadSystemFontFamilies: $e', logLevel: LogLevel.warning);
    return const [];
  }
}
