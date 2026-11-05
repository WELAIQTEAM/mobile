import 'package:fitai/core/logging/app_log_entry.dart';
import 'package:fitai/core/logging/app_log_level.dart';
import 'package:fitai/core/logging/app_log_sink.dart';
import 'package:fitai/core/logging/app_logger.dart';

class FilteringAppLogger implements AppLogger {
  FilteringAppLogger({
    required this.minimumLevel,
    required List<AppLogSink> sinks,
  }) : _sinks = List.unmodifiable(sinks);

  final AppLogLevel minimumLevel;
  final List<AppLogSink> _sinks;

  void _log(AppLogLevel level, String message, {Object? error, StackTrace? stackTrace}) {
    if (level.index < minimumLevel.index) return;
    final entry = AppLogEntry(level: level, message: message, error: error, stackTrace: stackTrace);
    for (final sink in _sinks) {
      sink.log(entry);
    }
  }

  @override
  void debug(String message) => _log(AppLogLevel.debug, message);

  @override
  void info(String message) => _log(AppLogLevel.info, message);

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(AppLogLevel.warning, message, error: error, stackTrace: stackTrace);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(AppLogLevel.error, message, error: error, stackTrace: stackTrace);

  @override
  void fatal(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(AppLogLevel.fatal, message, error: error, stackTrace: stackTrace);
}
