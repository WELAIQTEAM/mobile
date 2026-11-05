import 'package:fitai/core/logging/app_log_entry.dart';

/// Destination for application logs, such as a local console or error reporter.
abstract interface class AppLogSink {
  void log(AppLogEntry entry);
}

