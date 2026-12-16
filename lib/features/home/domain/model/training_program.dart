typedef ProgramSchedule = ({List<int> weekdays, List<String> templateIds});
typedef ProgramPhase = ({String title, int durationWeeks});
typedef WorkoutCounts = ({int total, int finished});

typedef ProgramChange = ({DateTime? createdAt, String? provider, String? prompt, String? summary});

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
    this.createdBy,
    this.createdAt,
    this.averagePlannedDurationMinutes,
    this.originalPrompt,
    this.originalPromptPreview,
    this.changes = const [],
  });

  final String? createdBy, originalPrompt, originalPromptPreview;
  final DateTime? createdAt;
  final int? averagePlannedDurationMinutes;
  final List<ProgramChange> changes;
  final String id, title, status;
  final DateTime? startDate;
  final int durationWeeks;
  final List<ProgramPhase> phases;
  final WorkoutCounts counts;
  final List<int> weekdays;
  final List<String> templateIds;

  final int? currentWeek, currentPhase;

  bool get isOpen => status == 'active' || status == 'draft';
  int? get displayWeek => currentWeek ?? (startDate == null ? 1 : null);
  int? get displayPhase => currentPhase ?? (displayWeek == 1 && phases.isNotEmpty ? 1 : null);

  String? templateOn(DateTime date, {DateTime? previewWeekStart}) {
    final start = startDate ?? previewWeekStart;
    if (start == null) return null;
    final first = DateTime.utc(start.year, start.month, start.day);
    final day = DateTime.utc(date.year, date.month, date.day);
    final elapsed = day.difference(first).inDays;
    if (elapsed < 0 || templateIds.isEmpty || !weekdays.contains(day.weekday)) {
      return null;
    }
    var index = (elapsed ~/ 7) * weekdays.length;
    for (var offset = 0; offset < elapsed % 7; offset++) {
      if (weekdays.contains((first.weekday - 1 + offset) % 7 + 1)) index++;
    }
    return templateIds[index % templateIds.length];
  }
}

extension CurrentTrainingProgram on Iterable<TrainingProgram> {
  TrainingProgram? selectedOrCurrent(String? id) =>
      where((program) => program.id == id).firstOrNull ??
      currentProgram ??
      where((program) => program.status == 'draft').firstOrNull;

  TrainingProgram? get currentProgram => where((program) => program.status == 'active').firstOrNull;
}
