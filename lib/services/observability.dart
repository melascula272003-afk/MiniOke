import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

/// Structured logger. Output goes to the Dart developer log, which is visible
/// in `flutter run`, DevTools and logcat/Xcode consoles.
class AppLog {
  AppLog._();

  static LogLevel minLevel = kReleaseMode ? LogLevel.warning : LogLevel.debug;

  static void debug(String message, [Map<String, Object?>? fields]) =>
      _write(LogLevel.debug, message, fields);

  static void info(String message, [Map<String, Object?>? fields]) =>
      _write(LogLevel.info, message, fields);

  static void warning(String message, [Map<String, Object?>? fields]) =>
      _write(LogLevel.warning, message, fields);

  static void error(
    String message, [
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? fields,
  ]) => _write(
    LogLevel.error,
    message,
    {...?fields, if (error != null) 'error': '$error'},
    error: error,
    stackTrace: stackTrace,
  );

  /// `[LEVEL] message key=value ...` - stable and easy to grep.
  static String formatMessage(
    LogLevel level,
    String message, [
    Map<String, Object?>? fields,
  ]) {
    final buffer = StringBuffer('[${level.name.toUpperCase()}] $message');
    if (fields != null && fields.isNotEmpty) {
      fields.forEach((key, value) => buffer.write(' $key=$value'));
    }
    return buffer.toString();
  }

  static void _write(
    LogLevel level,
    String message,
    Map<String, Object?>? fields, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level.index < minLevel.index) return;
    developer.log(
      formatMessage(level, message, fields),
      name: 'MiniOke',
      level: switch (level) {
        LogLevel.debug => 500,
        LogLevel.info => 800,
        LogLevel.warning => 900,
        LogLevel.error => 1000,
      },
      error: error,
      stackTrace: stackTrace,
    );
  }
}

/// Pluggable crash sink. The default only logs; a remote adapter (for example
/// Sentry) can be registered via [Observability.configure] when a DSN and
/// account exist.
abstract interface class CrashReporter {
  Future<void> captureError(
    Object error,
    StackTrace stackTrace, {
    Map<String, Object?>? context,
  });
}

class LoggingCrashReporter implements CrashReporter {
  const LoggingCrashReporter();

  @override
  Future<void> captureError(
    Object error,
    StackTrace stackTrace, {
    Map<String, Object?>? context,
  }) async {
    AppLog.error('Unhandled error', error, stackTrace, context);
  }
}

class Observability {
  Observability._();

  static CrashReporter _crashReporter = const LoggingCrashReporter();

  static CrashReporter get crashReporter => _crashReporter;

  static void configure({CrashReporter? crashReporter, LogLevel? minLogLevel}) {
    if (crashReporter != null) _crashReporter = crashReporter;
    if (minLogLevel != null) AppLog.minLevel = minLogLevel;
  }

  /// Reports an error through the configured [CrashReporter].
  static Future<void> reportError(
    Object error,
    StackTrace stackTrace, {
    Map<String, Object?>? context,
  }) => _crashReporter.captureError(error, stackTrace, context: context);

  /// Installs Flutter/platform/zone error handlers, then runs [body].
  /// Call once from `main()` instead of calling `runApp` directly.
  static void runGuarded(void Function() body) {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      unawaited(
        reportError(
          details.exception,
          details.stack ?? StackTrace.current,
          context: {'library': details.library},
        ),
      );
    };

    PlatformDispatcher.instance.onError = (error, stackTrace) {
      unawaited(reportError(error, stackTrace));
      return true;
    };

    runZonedGuarded(body, (error, stackTrace) {
      unawaited(reportError(error, stackTrace));
    });
  }
}
