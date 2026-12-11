import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';

typedef JournalValues = ({WorkoutSetOutcome outcome, num? weight, int? reps, int? seconds, num? distance});

JournalValues valuesOf(WorkoutSetExecution set) => (
  outcome: set.outcome,
  weight: set.weightKg,
  reps: set.repetitions,
  seconds: set.durationSec,
  distance: set.distanceM,
);

extension JournalSetEdit on JournalValues {
  bool changes(WorkoutSetExecution set) {
    if (outcome == WorkoutSetOutcome.skipped && set.outcome == outcome) return false;
    return this != valuesOf(set);
  }
}

abstract class WorkoutJournalDetailsViewState {
  Workout? get workout;
  WorkoutHistory? get history;
  bool get isLoading;
  bool get hasError;
  String? get programPeriod;
  int? get programWeek;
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
    this.history,
    this.programs = const [],
    this.isLoading = true,
    this.hasError = false,
    this.mode = JournalDetailsMode.history,
    this.edits = const {},
    this.notes = const {},
    this.saving = false,
    this.personalBests = 0,
  });
  factory WorkoutJournalDetailsPresentationViewState.initial(
    WorkoutJournalDetailsInitialParams params, {
    List<TrainingProgram> programs = const [],
  }) => WorkoutJournalDetailsPresentationViewState(
    programs: programs,
    mode: params.mode,
    workout: params.workout,
    history: params.history,
    isLoading: params.workout == null,
  );
  @override
  final WorkoutHistory? history;
  final List<TrainingProgram> programs;
  late final _program = programs.where((p) => p.id == (workout?.programId ?? history?.programId)).firstOrNull;
  @override
  late final int? programWeek = _week();

  int? _week() {
    final p = _program;
    final date = (workout?.scheduledDate ?? workout?.startedAt ?? history?.startedAt)?.toLocal();
    if (p == null || date == null) return null;
    final start = p.startDate?.toLocal();
    if (start == null) return null;
    final days = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
    if (days < 0 || days >= p.durationWeeks * 7) return null;
    return days ~/ 7 + 1;
  }

  @override
  String? get programPeriod {
    final week = programWeek, p = _program;
    if (week == null || p == null) return null;
    var end = 0;
    for (final (i, phase) in p.phases.indexed) {
      end += phase.durationWeeks;
      if (week <= end) return 'Week $week · Phase ${i + 1}';
    }
    return 'Week $week';
  }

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
  JournalValues? editFor(WorkoutSetExecution set) => edits[set.id] ?? edits[set.plannedSetId];
  @override
  JournalValues values(WorkoutSetExecution set) => editFor(set) ?? valuesOf(set);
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
    if (workout == null && history != null) {
      for (final exercise in history!.exercises) {
        for (final set in exercise.sets) {
          total++;
          if (set.outcome == WorkoutSetOutcome.skipped) continue;
          done++;
          reps += set.repetitions ?? 0;
          volume += (set.weightKg ?? 0) * (set.repetitions ?? 0);
        }
      }
      return (done: done, total: total, reps: reps, volume: volume);
    }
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

  // After a partial save the server may have assigned execution IDs to previously skipped sets.
  WorkoutJournalDetailsPresentationViewState rebaseEditsOn(Workout fresh) {
    final server = copyWith(workout: fresh, edits: const {}, notes: const {});
    final remainingNotes = <String, String>{};
    final remainingEdits = <String, JournalValues>{};
    for (final item in server.groups.expand((group) => group.exercises)) {
      final execution = server.executionFor(item);
      final note = notes[execution.id];
      if (note != null && note != (execution.notes ?? '')) remainingNotes[execution.id] = note;
      for (final set in server.setsFor(item)) {
        final edit = editFor(set);
        if (edit != null && edit.changes(set)) remainingEdits[set.id] = edit;
      }
    }
    return server.copyWith(edits: Map.unmodifiable(remainingEdits), notes: Map.unmodifiable(remainingNotes));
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
    programs: programs,
    personalBests: personalBests ?? this.personalBests,
    workout: workout ?? this.workout,
    history: history,
    isLoading: isLoading ?? this.isLoading,
    hasError: hasError ?? this.hasError,
    saving: saving ?? this.saving,
    mode: mode ?? this.mode,
    edits: edits ?? this.edits,
    notes: notes ?? this.notes,
  );
}
