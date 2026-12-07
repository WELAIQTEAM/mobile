import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart' show DateUtils;

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/failures/create_workout_failure.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/presentation/planned_set_format.dart';

import 'package:fitai/features/home/domain/model/home_live_workout.dart';

import 'package:fitai/features/home/domain/model/training_program.dart';

typedef HomeFeaturedExercise = ({String name, String? detail});

List<HomeFeaturedExercise> homeFeaturedExercises(Workout workout) {
  final plan = [...workout.plan]..sort((a, b) => a.position.compareTo(b.position));
  if (plan.isEmpty) return [for (final e in workout.exercises) (name: e.name, detail: null)];
  final names = {
    for (final e in workout.exercises) e.id: e.name,
  };
  return [for (final item in plan) (name: names[item.exerciseId] ?? 'Exercise', detail: _planTarget(item))];
}

String? _planTarget(PlannedExercise exercise) {
  final all = exercise.sets;
  if (all.isEmpty) return null;
  if (all.every((s) => s.kind == 'warmup')) return 'Warm-up';
  if (all.every((s) => s.kind == 'cooldown')) return 'Cool-down';
  final working = exercise.workingSets;
  if (working.isEmpty) return plannedExerciseSummary(exercise);
  final first = working.first;
  if (first.minReps != null &&
      working.every(
        (s) =>
            s.minReps == first.minReps &&
            s.maxReps == first.maxReps &&
            s.targetWeightKg == null &&
            s.targetDistanceM == null &&
            s.targetDurationSec == null,
      )) {
    final range = first.maxReps == null || first.maxReps == first.minReps
        ? '${first.minReps}'
        : '${first.minReps}–${first.maxReps}';
    return '${working.length} × $range';
  }
  return plannedExerciseSummary(exercise);
}

typedef HomeCompletedStats = ({num volume, int? personalBests});

DateTime? homeWorkoutDate(WorkoutSummary workout) => workout.status == 'finished'
    ? workout.startedAt?.toLocal() ?? workout.scheduledDate
    : workout.scheduledDate ?? (workout.status == 'in_progress' ? workout.startedAt?.toLocal() : null);

abstract class HomeViewState {
  TrainingProgram? get program;
  int get finishedThisWeek;
  List<TrainingProgram> get openPrograms;
  bool get programsLoaded;
  HomeLiveWorkout? get liveWorkout;
  DateTime get calendarStart;
  DateTime get selectedDate;
  List<WorkoutSummary> get recommendedWorkouts;
  List<WorkoutSummary> get otherWorkouts;
  Map<String, List<String>> get workoutMuscles;
  Map<String, HomeCompletedStats> get completedStats;
  Map<String, List<HomeFeaturedExercise>> get featuredExercises;
  ({bool planned, bool done}) markersForDay(DateTime date);
  bool get canLoadAvailable;
  bool get availableFailed;
  bool get showEmptyDay;
  bool get canRetryLoad;
}

class HomePresentationViewState implements HomeViewState {
  HomePresentationViewState({
    this.selectedProgramId,
    this.programs = const None(),
    required this.loadResult,
    required this.createResult,
    required this.calendarStart,
    required this.selectedDate,
    this.live = const None(),
    this.liveFailed = false,
    this.available = const [],
    this.canLoadAvailable = false,
    this.availableFailed = false,
    this.awaitingHistory = const {},
    this.historyResult = const FutureResult.empty(),
    this.completedStats = const {},
  });

  factory HomePresentationViewState.initial(HomeInitialParams params) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return HomePresentationViewState(
      loadResult: const FutureResult<Either<HomeFailure, HomeContent>>.empty(),
      createResult: const FutureResult<Either<CreateWorkoutFailure, Workout>>.empty(),
      calendarStart: DateTime(today.year, today.month, today.day - today.weekday + 1),
      selectedDate: today,
    );
  }

  final FutureResult<Either<HomeFailure, HomeContent>> loadResult;
  final FutureResult<Either<CreateWorkoutFailure, Workout>> createResult;
  @override
  final DateTime calendarStart;
  @override
  final DateTime selectedDate;

  final FutureResult<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> historyResult;
  final Option<List<TrainingProgram>> programs;
  @override
  bool get programsLoaded => programs.isSome();
  final String? selectedProgramId;
  @override
  late final List<TrainingProgram> openPrograms = [
    for (final p in programs.toNullable() ?? const <TrainingProgram>[])
      if (p.status == 'active' || p.status == 'scheduled') p,
  ];
  @override
  late final TrainingProgram? program =
      openPrograms.where((p) => p.id == selectedProgramId).firstOrNull ??
      openPrograms.where((p) => p.status == 'active').firstOrNull ??
      openPrograms.firstOrNull;

  bool _matchesProgram(String? id) => id == null || !programsLoaded || id == program?.id;
  final Option<HomeLiveWorkout> live;
  final bool liveFailed;
  final List<Workout> available;
  @override
  final bool canLoadAvailable;
  @override
  final bool availableFailed;
  @override
  HomeLiveWorkout? get liveWorkout => live.toNullable();
  final Map<String, Workout> awaitingHistory;
  late final historyById = {
    for (final workout in historyResult.result?.getSuccess() ?? const <WorkoutHistory>[]) workout.id: workout,
  };
  late final _listedWorkouts = loadResult.result?.getSuccess()?.workouts ?? const <Workout>[];
  late final List<WorkoutSummary> workouts = [
    if (liveWorkout case final session?
        when _matchesProgram(session.workout.programId) &&
            !_listedWorkouts.any((w) => w.id == session.workout.id) &&
            !historyById.containsKey(session.workout.id))
      session.workout,
    for (final workout in _listedWorkouts)
      if (_matchesProgram(workout.programId) &&
          !historyById.containsKey(workout.id) &&
          !awaitingHistory.containsKey(workout.id))
        workout.id == liveWorkout?.workout.id ? liveWorkout!.workout : workout,
    for (final workout in awaitingHistory.values)
      if (_matchesProgram(workout.programId) &&
          !historyById.containsKey(workout.id) &&
          workout.startedAt != null &&
          !workout.startedAt!.toLocal().isBefore(calendarStart) &&
          workout.startedAt!.toLocal().isBefore(
            DateTime(calendarStart.year, calendarStart.month, calendarStart.day + 7),
          ))
        workout,
    for (final workout in historyById.values)
      if (program == null || _matchesProgram(workout.programId))
        WorkoutSummary(
          programId: workout.programId,
          id: workout.id,
          title: workout.title,
          status: 'finished',
          startedAt: workout.startedAt,
          finishedAt: workout.finishedAt,
        ),
  ];
  @override
  late final finishedThisWeek = workouts
      .where((w) {
        final day = homeWorkoutDate(w);
        final end = DateTime(calendarStart.year, calendarStart.month, calendarStart.day + 7);
        return w.status == 'finished' && day != null && !day.isBefore(calendarStart) && day.isBefore(end);
      })
      .map((w) => w.id)
      .toSet()
      .length;
  @override
  late final recommendedWorkouts = workouts
      .where((w) => DateUtils.isSameDay(homeWorkoutDate(w), selectedDate))
      .toList(growable: false);
  @override
  late final otherWorkouts = _availableForDay();

  @override
  late final Map<String, List<String>> workoutMuscles = _workoutMuscles();

  Map<String, List<String>> _workoutMuscles() {
    final names = loadResult.result?.getSuccess()?.muscleNames;
    if (names == null || names.isEmpty) return const {};
    return {
      for (final workout in [...recommendedWorkouts, ...otherWorkouts])
        workout.id: workout.muscleIdsByEngagement.map((id) => names[id]).whereType<String>().toList(),
    };
  }

  List<Workout> _availableForDay() {
    final hidden = {
      ...recommendedWorkouts.map((w) => w.id),
      ...historyById.keys,
      ...awaitingHistory.keys,
      if (liveWorkout case final live?) live.workout.id,
    };
    return [
      for (final workout in available)
        if (!hidden.contains(workout.id) &&
            _matchesProgram(workout.programId) &&
            !DateUtils.isSameDay(homeWorkoutDate(workout), selectedDate))
          workout,
    ];
  }

  @override
  final Map<String, HomeCompletedStats> completedStats;
  @override
  late final Map<String, List<HomeFeaturedExercise>> featuredExercises = {
    for (final w in recommendedWorkouts.whereType<Workout>())
      if (w.status != 'finished') w.id: homeFeaturedExercises(w),
  };
  @override
  ({bool planned, bool done}) markersForDay(DateTime date) {
    var planned = false;
    var done = false;
    for (final workout in workouts) {
      if (!DateUtils.isSameDay(homeWorkoutDate(workout), date)) continue;
      if (workout.status == 'finished') {
        done = true;
      } else {
        planned = true;
      }
    }
    return (planned: planned, done: done);
  }

  @override
  bool get showEmptyDay =>
      recommendedWorkouts.isEmpty && loadResult.result?.isRight() == true && historyResult.result?.isRight() == true;

  bool get isCreating => createResult.isPending;
  @override
  bool get canRetryLoad =>
      liveFailed ||
      loadResult.isRejected ||
      loadResult.result?.isFailure == true ||
      historyResult.isRejected ||
      historyResult.result?.isFailure == true;

  HomePresentationViewState copyWith({
    FutureResult<Either<HomeFailure, HomeContent>>? loadResult,
    FutureResult<Either<CreateWorkoutFailure, Workout>>? createResult,
    Map<String, HomeCompletedStats>? completedStats,
    DateTime? selectedDate,
    DateTime? calendarStart,
    String? selectedProgramId,
    Option<List<TrainingProgram>>? programs,
    Option<HomeLiveWorkout>? live,
    bool? liveFailed,
    List<Workout>? available,
    bool? canLoadAvailable,
    bool? availableFailed,
    Map<String, Workout>? awaitingHistory,
    FutureResult<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>>? historyResult,
  }) => HomePresentationViewState(
    selectedProgramId: selectedProgramId ?? this.selectedProgramId,
    programs: programs ?? this.programs,
    live: live ?? this.live,
    liveFailed: liveFailed ?? this.liveFailed,
    available: available ?? this.available,
    canLoadAvailable: canLoadAvailable ?? this.canLoadAvailable,
    availableFailed: availableFailed ?? this.availableFailed,
    loadResult: loadResult ?? this.loadResult,
    createResult: createResult ?? this.createResult,
    completedStats: completedStats ?? this.completedStats,
    calendarStart: calendarStart ?? this.calendarStart,
    selectedDate: selectedDate ?? this.selectedDate,
    historyResult: historyResult ?? this.historyResult,
    awaitingHistory: awaitingHistory ?? this.awaitingHistory,
  );
}
