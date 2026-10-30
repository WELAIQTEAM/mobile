class WorkoutSummary {
  const WorkoutSummary({
    required this.id,
    required this.title,
    required this.status,
    this.scheduledDate,
    this.startedAtMs,
    this.finishedAtMs,
    this.notes,
  });

  final String id;
  final String title;
  final String status;
  final DateTime? scheduledDate;
  final int? startedAtMs;
  final int? finishedAtMs;
  final String? notes;

  Duration? get duration => startedAtMs == null || finishedAtMs == null
      ? null
      : Duration(milliseconds: finishedAtMs! - startedAtMs!);
}
