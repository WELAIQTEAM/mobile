import 'package:fitai/core/logging/app_log_level.dart';

/// A log entry passed to the configured logging destinations.
class AppLogEntry {
  const AppLogEntry({
    required this.level,
    required this.message,
    this.error,
    this.stackTrace,
  });

  final AppLogLevel level;
  final String message;
  final Object? error;
  final StackTrace? stackTrace;
}

