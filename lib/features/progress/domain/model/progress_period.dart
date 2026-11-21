enum ProgressPeriod {
  week('week'),
  month('month'),
  threeMonths('three_months'),
  allTime('all_time');

  const ProgressPeriod(this.apiValue);
  final String apiValue;
}
