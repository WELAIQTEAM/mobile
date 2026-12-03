/// Converts a Unix timestamp in milliseconds to the device's local time.
///
/// If the timestamp is missing or outside DateTime's supported range,
/// [orElse] supplies a fallback when provided.
DateTime? dateTimeFromMilliseconds(int? milliseconds, {DateTime Function()? orElse}) {
  if (milliseconds == null) return orElse?.call();
  try {
    return DateTime.fromMillisecondsSinceEpoch(milliseconds);
  } on ArgumentError {
    return orElse?.call();
  }
}
