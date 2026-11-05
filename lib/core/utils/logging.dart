import 'dart:developer' as developer;

import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/logging/app_logger.dart';

void logError(
  Object? error, {
  StackTrace? stack,
  String? reason,
  bool fatal = false,
}) {
  final message = reason ?? error.toString();
  if (!getIt.isRegistered<AppLogger>()) {
    developer.log(message, error: error, stackTrace: stack, level: fatal ? 1000 : 900);
    return;
  }
  final logger = getIt<AppLogger>();
  if (fatal) {
    logger.fatal(message, error: error, stackTrace: stack);
  } else {
    logger.error(message, error: error, stackTrace: stack);
  }
}

void debugLog(String message, [Object? caller]) {
  if (!getIt.isRegistered<AppLogger>()) {
    developer.log(message, name: caller?.toString() ?? 'fitai');
    return;
  }
  getIt<AppLogger>().debug(caller == null ? message : '$caller: $message');
}
