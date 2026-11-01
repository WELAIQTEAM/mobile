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

extension DateTimeExtensions on DateTime {
  DateTime monthBegining() => DateTime(year, month, 1);

  DateTime monthEnd() => nextMonth().subtract(const Duration(seconds: 1));

  DateTime prevousMonth() => monthBegining().subtract(const Duration(days: 1)).monthBegining();

  DateTime nextMonth() {
    return (month < 12) ? DateTime(year, month + 1, 1) : DateTime(year + 1, 1, 1);
  }

  DateTime dayBegining() {
    return DateTime(year, month, day);
  }

  DateTime dayEnd() {
    return dayBegining().add(const Duration(days: 1));
  }

  bool isToday() {
    return dayBegining() == DateTime.now().dayBegining();
  }

  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}
