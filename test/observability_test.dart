import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/services/observability.dart';

class _FakeCrashReporter implements CrashReporter {
  final List<(Object, StackTrace, Map<String, Object?>?)> captures = [];

  @override
  Future<void> captureError(
    Object error,
    StackTrace stackTrace, {
    Map<String, Object?>? context,
  }) async {
    captures.add((error, stackTrace, context));
  }
}

void main() {
  group('AppLog', () {
    test('formats level, message and structured fields', () {
      expect(
        AppLog.formatMessage(LogLevel.warning, 'download failed', {
          'song': 'song-001',
          'attempt': 3,
        }),
        '[WARNING] download failed song=song-001 attempt=3',
      );
      expect(
        AppLog.formatMessage(LogLevel.info, 'no fields'),
        '[INFO] no fields',
      );
    });
  });

  group('Observability', () {
    test('reportError delegates to the configured crash reporter', () async {
      final original = Observability.crashReporter;
      final fake = _FakeCrashReporter();
      Observability.configure(crashReporter: fake);
      addTearDown(() => Observability.configure(crashReporter: original));

      final error = StateError('boom');
      final stack = StackTrace.current;
      await Observability.reportError(
        error,
        stack,
        context: {'screen': 'home'},
      );

      expect(fake.captures, hasLength(1));
      expect(fake.captures.single.$1, error);
      expect(fake.captures.single.$2, stack);
      expect(fake.captures.single.$3, {'screen': 'home'});
    });

    test('default reporter is the logging implementation', () {
      expect(Observability.crashReporter, isA<LoggingCrashReporter>());
    });
  });
}
