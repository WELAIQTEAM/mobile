class WorkoutSetDraft {
  const WorkoutSetDraft({
    required this.workoutId,
    required this.plannedExerciseId,
    required this.plannedSetId,
    required this.startedAtMs,
    required this.lastOpenedAtMs,
    this.finishedAtMs,
    this.repetitions,
    this.weightKg,
    this.executionId,
  });

  final String workoutId;
  final String plannedExerciseId;
  final String plannedSetId;
  final int startedAtMs;
  final int lastOpenedAtMs;
  final int? finishedAtMs;
  final int? repetitions;
  final int? weightKg;
  final String? executionId;

  WorkoutSetDraft openedAt(int timestamp) => WorkoutSetDraft(
    workoutId: workoutId,
    plannedExerciseId: plannedExerciseId,
    plannedSetId: plannedSetId,
    startedAtMs: startedAtMs,
    lastOpenedAtMs: timestamp,
    finishedAtMs: finishedAtMs,
    repetitions: repetitions,
    weightKg: weightKg,
    executionId: executionId,
  );

  WorkoutSetDraft editable() => WorkoutSetDraft(
    workoutId: workoutId,
    plannedExerciseId: plannedExerciseId,
    plannedSetId: plannedSetId,
    startedAtMs: startedAtMs,
    lastOpenedAtMs: lastOpenedAtMs,
    repetitions: repetitions,
    weightKg: weightKg,
    executionId: executionId,
  );

  WorkoutSetDraft completed({
    required int finishedAtMs,
    required int repetitions,
    required int weightKg,
    String? executionId,
  }) => WorkoutSetDraft(
    workoutId: workoutId,
    plannedExerciseId: plannedExerciseId,
    plannedSetId: plannedSetId,
    startedAtMs: startedAtMs,
    lastOpenedAtMs: lastOpenedAtMs,
    finishedAtMs: this.finishedAtMs ?? finishedAtMs,
    repetitions: this.finishedAtMs == null ? repetitions : this.repetitions ?? repetitions,
    weightKg: this.finishedAtMs == null ? weightKg : this.weightKg ?? weightKg,
    executionId: executionId ?? this.executionId,
  );
}
