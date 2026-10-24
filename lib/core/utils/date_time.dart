extension DateTimeExtensions on DateTime {
  DateTime monthBegining() => DateTime(year, month, 1);

  DateTime monthEnd() => nextMonth().subtract(const Duration(seconds: 1));

  DateTime prevousMonth() =>
      monthBegining().subtract(const Duration(days: 1)).monthBegining();

  DateTime nextMonth() {
    return (month < 12)
        ? DateTime(year, month + 1, 1)
        : DateTime(year + 1, 1, 1);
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
