typedef ProgramSchedule = ({List<int> weekdays, List<String> templateIds});
typedef ProgramPhase = ({String title, int durationWeeks});
typedef WorkoutCounts = ({int total, int finished, int skipped});

class TrainingProgram {
  const TrainingProgram({
    required this.id,
    required this.title,
    required this.status,
    required this.startDate,
    required this.durationWeeks,
    required this.phases,
    required this.counts,
    this.weekdays = const [],
    this.templateIds = const [],
    this.currentWeek,
    this.currentPhase,
    this.closedAt,
    this.closureReason,
    this.replacedByProgramId,
  });

  final String id, title, status;
  final DateTime startDate;
  final int durationWeeks;
  final List<ProgramPhase> phases;
  final WorkoutCounts counts;
  final List<int> weekdays;
  final List<String> templateIds;

  String? templateOn(DateTime date) {
    final first = DateTime.utc(startDate.year, startDate.month, startDate.day);
    final day = DateTime.utc(date.year, date.month, date.day);
    final elapsed = day.difference(first).inDays;
    if (elapsed < 0 || elapsed >= durationWeeks * 7 || templateIds.isEmpty || !weekdays.contains(day.weekday)) {
      return null;
    }
    var index = (elapsed ~/ 7) * weekdays.length;
    for (var offset = 0; offset < elapsed % 7; offset++) {
      if (weekdays.contains((first.weekday - 1 + offset) % 7 + 1)) index++;
    }
    return templateIds[index % templateIds.length];
  }

  final int? currentWeek, currentPhase;
  final DateTime? closedAt;
  final String? closureReason, replacedByProgramId;
}

extension CurrentTrainingProgram on Iterable<TrainingProgram> {
  TrainingProgram? get currentProgram =>
      where((program) => program.status == 'active').firstOrNull ??
      where((program) => program.status == 'scheduled').firstOrNull;
}
