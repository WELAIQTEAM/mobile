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
  final int? currentWeek, currentPhase;
  final DateTime? closedAt;
  final String? closureReason, replacedByProgramId;
}

extension CurrentTrainingProgram on Iterable<TrainingProgram> {
  TrainingProgram? get currentProgram =>
      where((program) => program.status == 'active').firstOrNull ??
      where((program) => program.status == 'scheduled').firstOrNull;
}
