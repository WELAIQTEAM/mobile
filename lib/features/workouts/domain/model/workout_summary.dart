class WorkoutSummary {
  const WorkoutSummary({
    required this.id,
    required this.title,
    required this.status,
    this.scheduledDate,
    this.startedAt,
    this.finishedAt,
    this.notes,
  });

  final String id;
  final String title;
  final String status;
  final DateTime? scheduledDate;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String? notes;

  Duration? get duration => startedAt == null || finishedAt == null ? null : finishedAt!.difference(startedAt!);
}
