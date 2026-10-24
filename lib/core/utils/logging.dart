import 'dart:developer' as developer;

void logError(
  Object? error, {
  StackTrace? stack,
  String? reason,
  bool fatal = false,
}) {
  developer.log(
    reason ?? error.toString(),
    error: error,
    stackTrace: stack,
    level: fatal ? 1000 : 900,
  );
}

void debugLog(String message, [Object? caller]) {
  developer.log(message, name: caller?.toString() ?? 'fitai');
}
