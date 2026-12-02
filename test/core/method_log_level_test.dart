import 'dart:async';

import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('coreFailureLogLevel', () {
    test('silences failures caused by an unavailable Core', () {
      for (final code in ['transport_disconnected', 'transport_error']) {
        expect(
          coreFailureLogLevel(CoreMethodException(code: code, message: code)),
          LogLevel.debug,
          reason: code,
        );
      }
      expect(
        coreFailureLogLevel(TimeoutException('Core method timed out')),
        LogLevel.debug,
      );
    });

    test('keeps Core reported failures visible', () {
      expect(
        coreFailureLogLevel(
          const CoreMethodException(
            code: 'core_error',
            message: 'config not found',
          ),
        ),
        LogLevel.warning,
      );
      expect(
        coreFailureLogLevel(
          const CoreMethodException(
            code: 'empty_result',
            message: 'Core returned an empty config result',
          ),
        ),
        LogLevel.warning,
      );
    });

    test('keeps unrelated failures visible', () {
      expect(coreFailureLogLevel(StateError('boom')), LogLevel.warning);
      expect(coreFailureLogLevel(null), LogLevel.warning);
    });
  });

  group('CoreMethodException', () {
    test('marks only transport codes as an unavailable Core', () {
      expect(
        const CoreMethodException(
          code: 'transport_disconnected',
          message: '',
        ).isCoreUnavailable,
        isTrue,
      );
      expect(
        const CoreMethodException(
          code: 'core_error',
          message: '',
        ).isCoreUnavailable,
        isFalse,
      );
    });
  });

  group('isUnansweredCoreError', () {
    test('is true for a call the transport dropped before an answer', () {
      for (final code in [
        'transport_disconnected',
        'transport_error',
        'empty_response',
      ]) {
        expect(
          isUnansweredCoreError(CoreMethodException(code: code, message: '')),
          isTrue,
          reason: code,
        );
      }
    });

    test('is false for a Core that answered with an error', () {
      expect(
        isUnansweredCoreError(
          const CoreMethodException(code: 'core_error', message: ''),
        ),
        isFalse,
      );
    });

    test('is true for an unanswered error wrapped by Future.wait', () {
      expect(
        isUnansweredCoreError(
          ParallelWaitError(
            [null],
            [
              AsyncError(
                const CoreMethodException(
                  code: 'empty_response',
                  message: 'empty network extension response',
                ),
                StackTrace.empty,
              ),
            ],
          ),
        ),
        isTrue,
      );
      expect(
        isUnansweredCoreError(
          ParallelWaitError(
            [null],
            [
              AsyncError(
                const CoreMethodException(code: 'core_error', message: ''),
                StackTrace.empty,
              ),
            ],
          ),
        ),
        isFalse,
      );
    });

    test('is true for an unanswered error wrapped by a record wait', () async {
      Object? caught;
      try {
        await (
          Future<int>.error(
            const CoreMethodException(
              code: 'empty_response',
              message: 'empty network extension response',
            ),
          ),
          Future<void>.delayed(Duration.zero),
        ).wait;
      } catch (error) {
        caught = error;
      }
      expect(isUnansweredCoreError(caught), isTrue);
    });
  });
}
