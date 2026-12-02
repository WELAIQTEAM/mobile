import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';

typedef JournalValues = ({WorkoutSetOutcome outcome, num? weight, int? reps, int? seconds, num? distance});

JournalValues valuesOf(WorkoutSetExecution set) => (
  outcome: set.outcome,
  weight: set.weightKg,
  reps: set.repetitions,
  seconds: set.durationSec,
  distance: set.distanceM,
);

abstract class WorkoutJournalDetailsViewState {
  Workout? get workout;
  bool get isLoading;
  bool get hasError;
  int get personalBests;
  bool get saving;
  bool get showSave;
  JournalDetailsMode get mode;
  List<WorkoutExerciseGroup> get groups;
  WorkoutExerciseExecution executionFor(WorkoutExercise item);
  List<WorkoutSetExecution> setsFor(WorkoutExercise item);
  JournalValues values(WorkoutSetExecution set);
  String note(WorkoutExerciseExecution execution);
  ({int done, int total, int reps, num volume}) get metrics;
}

class WorkoutJournalDetailsPresentationViewState implements WorkoutJournalDetailsViewState {
  WorkoutJournalDetailsPresentationViewState({
    this.workout,
    this.isLoading = true,
    this.hasError = false,
    this.mode = JournalDetailsMode.history,
    this.edits = const {},
    this.notes = const {},
    this.saving = false,
    this.personalBests = 0,
  });
  factory WorkoutJournalDetailsPresentationViewState.initial(WorkoutJournalDetailsInitialParams params) =>
      WorkoutJournalDetailsPresentationViewState(
        mode: params.mode,
        workout: params.workout,
        isLoading: params.workout == null,
      );
  @override
  final Workout? workout;
  @override
  final bool isLoading, hasError, saving;
  @override
  final int personalBests;
  @override
  final JournalDetailsMode mode;
  final Map<String, JournalValues> edits;
  final Map<String, String> notes;
  @override
  bool get showSave => mode == JournalDetailsMode.review || edits.isNotEmpty || notes.isNotEmpty;
  @override
  JournalValues values(WorkoutSetExecution set) => edits[set.id] ?? valuesOf(set);
  @override
  String note(WorkoutExerciseExecution execution) => notes[execution.id] ?? execution.notes ?? '';
  late final Map<String, WorkoutExerciseExecution> _executions = {
    for (final e in workout?.executions ?? const <WorkoutExerciseExecution>[]) e.plannedExerciseId ?? e.id: e,
  };
  @override
  late final List<WorkoutExerciseGroup> groups = _groups();
  List<WorkoutExerciseGroup> _groups() {
    final w = workout;
    if (w == null) return [];
    final exercises = {for (final e in w.exercises) e.id: e};
    final plans = {for (final p in w.plan) p.id: p};
    final items = <WorkoutExercise>[];
    final executions = [...w.executions]
      ..sort(
        (a, b) => (plans[a.plannedExerciseId]?.position ?? a.position ?? 999999).compareTo(
          plans[b.plannedExerciseId]?.position ?? b.position ?? 999999,
        ),
      );
    for (final e in executions) {
      final original = plans[e.plannedExerciseId];
      final id = e.actualExerciseId ?? original?.exerciseId ?? '';
      final p = original ?? PlannedExercise(id: e.id, exerciseId: id, position: e.position ?? 0, sets: const []);
      final exercise =
          exercises[id] ??
          Exercise(id: id, name: 'Exercise', measurementType: 'reps', categoryId: 0, muscles: const []);

      items.add(WorkoutExercise(p, exercise));
    }
    return groupWorkoutExercises(items);
  }

  @override
  WorkoutExerciseExecution executionFor(WorkoutExercise item) => _executions[item.planned.id]!;
  @override
  List<WorkoutSetExecution> setsFor(WorkoutExercise item) {
    final e = executionFor(item);
    if (e.outcome == 'skipped' && e.sets.isEmpty) {
      return [
        for (final s in item.planned.sets)
          WorkoutSetExecution(
            id: s.id,
            plannedSetId: s.id,
            outcome: WorkoutSetOutcome.skipped,
            kind: s.kind,
            repetitions: s.minReps ?? s.maxReps,
            weightKg: s.targetWeightKg,
            durationSec: s.targetDurationSec,
            distanceM: s.targetDistanceM,
          ),
      ];
    }
    final positions = {for (final s in item.planned.sets) s.id: s.position};
    int order(WorkoutSetExecution s) => positions[s.plannedSetId] ?? (item.planned.sets.length + (s.position ?? 0));
    return [...e.sets]..sort((a, b) => order(a).compareTo(order(b)));
  }

  @override
  ({int done, int total, int reps, num volume}) get metrics {
    var done = 0, total = 0, reps = 0;
    num volume = 0;
    for (final group in groups) {
      for (final item in group.exercises) {
        for (final set in setsFor(item)) {
          total++;
          final v = values(set);
          if (v.outcome == WorkoutSetOutcome.skipped) continue;
          done++;
          reps += v.reps ?? 0;
          volume += (v.reps ?? 0) * (v.weight ?? 0);
        }
      }
    }
    return (done: done, total: total, reps: reps, volume: volume);
  }

  WorkoutJournalDetailsPresentationViewState copyWith({
    Workout? workout,
    int? personalBests,
    bool? isLoading,
    bool? hasError,
    bool? saving,
    JournalDetailsMode? mode,
    Map<String, JournalValues>? edits,
    Map<String, String>? notes,
  }) => WorkoutJournalDetailsPresentationViewState(
    personalBests: personalBests ?? this.personalBests,
    workout: workout ?? this.workout,
    isLoading: isLoading ?? this.isLoading,
    hasError: hasError ?? this.hasError,
    saving: saving ?? this.saving,
    mode: mode ?? this.mode,
    edits: edits ?? this.edits,
    notes: notes ?? this.notes,
  );
}
