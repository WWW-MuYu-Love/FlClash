import 'dart:async';

import 'package:fl_clash/enum/enum.dart';

/// [code] is the protocol's error kind, narrowed to a rejection's `reason`
/// when it names one.
class CoreMethodException implements Exception {
  final String code;
  final String message;
  final Object? details;

  const CoreMethodException({
    required this.code,
    required this.message,
    this.details,
  });

  factory CoreMethodException.fromError(Map<String, Object?> error) {
    final data = error['data'];
    final fields = data is Map ? Map<String, Object?>.from(data) : null;
    final kind = fields?['kind'] as String? ?? 'internal';
    final reason = fields?['reason'];
    return CoreMethodException(
      code: reason is String && reason.isNotEmpty ? reason : kind,
      message: error['message'] as String? ?? '',
      details: fields,
    );
  }

  bool get isCoreUnavailable => const {
    'transport_disconnected',
    'transport_error',
    'core_unavailable',
    'session_superseded',
  }.contains(code);

  /// Answered before `core.init` ran; retry, never a banner.
  bool get isCoreNotReady =>
      message.contains('engine is not initialized') ||
      message.contains('core.init has not run');

  String get kind => switch (details) {
    {'kind': final String kind} => kind,
    _ => code,
  };

  /// The message with where in the profile or recipe its issues are, which
  /// the Core gives apart from it.
  String get rejection {
    final where = [
      if (details case {'issues': final List<Object?> issues})
        for (final issue in issues)
          if (issue case {
            'path': final String path,
          } when path.isNotEmpty && !message.contains(path))
            path,
    ];
    return where.isEmpty ? message : '$message (${where.join(', ')})';
  }

  @override
  String toString() => 'CoreMethodException($code, $message, $details)';
}

/// A Core that never answered, as opposed to one that answered with an error.
bool isUnansweredCoreError(Object? error) => switch (error) {
  TimeoutException() => true,
  CoreMethodException(:final isCoreUnavailable) => isCoreUnavailable,
  _ => false,
};

LogLevel coreFailureLogLevel(Object? error) {
  if (error is TimeoutException || error is CoreNotRunningException) {
    return LogLevel.debug;
  }
  if (error is! CoreMethodException) {
    return LogLevel.warning;
  }
  return error.isCoreUnavailable ||
          error.isCoreNotReady ||
          error.code == 'cancelled'
      ? LogLevel.debug
      : LogLevel.warning;
}

/// The tunnel is off, so the extension Core is not running and there is
/// nothing to dial. As in the formal release this is a quiet state, not
/// an error to banner.
class CoreNotRunningException implements Exception {
  const CoreNotRunningException();

  @override
  String toString() => 'CoreNotRunningException: the tunnel is not running';
}
