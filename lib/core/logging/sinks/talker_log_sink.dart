import 'package:fitai/core/logging/app_log_entry.dart';
import 'package:fitai/core/logging/app_log_level.dart';
import 'package:fitai/core/logging/app_log_sink.dart';
import 'package:talker/talker.dart';

class TalkerLogSink implements AppLogSink {
  const TalkerLogSink(this._talker);

  final Talker _talker;

  @override
  void log(AppLogEntry entry) {
    switch (entry.level) {
      case AppLogLevel.debug:
        _talker.debug(entry.message, entry.error, entry.stackTrace);
      case AppLogLevel.info:
        _talker.info(entry.message, entry.error, entry.stackTrace);
      case AppLogLevel.warning:
        _talker.warning(entry.message, entry.error, entry.stackTrace);
      case AppLogLevel.error:
        _talker.error(entry.message, entry.error, entry.stackTrace);
      case AppLogLevel.fatal:
        _talker.critical(entry.message, entry.error, entry.stackTrace);
    }
  }
}
