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

typedef HomeFeaturedExercise = ({String name, String? detail});

List<HomeFeaturedExercise> homeFeaturedExercises(WorkoutSummary summary, Workout? details) {
  final plan = [...?details?.plan]..sort((a, b) => a.position.compareTo(b.position));
  if (plan.isEmpty) return [for (final e in summary.exercises) (name: e.name, detail: null)];
  final names = {
    for (final e in [...summary.exercises, ...?details?.exercises]) e.id: e.name,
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
  HomeLiveWorkout? get liveWorkout;
  DateTime get calendarStart;
  DateTime get selectedDate;
  List<WorkoutSummary> get recommendedWorkouts;
  List<WorkoutSummary> get otherWorkouts;
  Map<String, HomeCompletedStats> get completedStats;
  Map<String, List<HomeFeaturedExercise>> get featuredExercises;
  ({bool planned, bool done}) markersForDay(DateTime date);
  bool get showEmptyDay;
  bool get isLoading;
  bool get canRetryLoad;
}

class HomePresentationViewState implements HomeViewState {
  HomePresentationViewState({
    required this.loadResult,
    required this.createResult,
    required this.calendarStart,
    required this.selectedDate,
    this.live = const None(),
    this.liveFailed = false,
    this.awaitingHistory = const {},
    this.historyResult = const FutureResult.empty(),
    this.completedStats = const {},
    this.featuredExercises = const {},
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
  final Option<HomeLiveWorkout> live;
  final bool liveFailed;
  @override
  HomeLiveWorkout? get liveWorkout => live.toNullable();
  final Map<String, Workout> awaitingHistory;
  late final historyById = {
    for (final workout in historyResult.result?.getSuccess() ?? const <WorkoutHistory>[]) workout.id: workout,
  };
  late final List<WorkoutSummary> workouts = [
    if (liveWorkout case final session?) session.workout,
    for (final workout in loadResult.result?.getSuccess()?.workouts ?? const <WorkoutSummary>[])
      if (!historyById.containsKey(workout.id) && workout.id != liveWorkout?.workout.id) workout,
    for (final workout in awaitingHistory.values)
      if (!historyById.containsKey(workout.id) &&
          workout.startedAt != null &&
          !workout.startedAt!.toLocal().isBefore(calendarStart) &&
          workout.startedAt!.toLocal().isBefore(
            DateTime(calendarStart.year, calendarStart.month, calendarStart.day + 7),
          ))
        workout,
    for (final workout in historyById.values)
      WorkoutSummary(
        id: workout.id,
        title: workout.title,
        status: 'finished',
        startedAt: workout.startedAt,
        finishedAt: workout.finishedAt,
      ),
  ];
  @override
  late final recommendedWorkouts = workouts
      .where((w) => DateUtils.isSameDay(homeWorkoutDate(w), selectedDate))
      .toList(growable: false);
  @override
  late final otherWorkouts = workouts
      .where(
        (w) =>
            w.id != liveWorkout?.workout.id &&
            w.status != 'finished' &&
            !DateUtils.isSameDay(homeWorkoutDate(w), selectedDate),
      )
      .toList(growable: false);

  @override
  final Map<String, HomeCompletedStats> completedStats;
  @override
  final Map<String, List<HomeFeaturedExercise>> featuredExercises;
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

  @override
  bool get isLoading =>
      liveWorkout == null &&
      recommendedWorkouts.isEmpty &&
      otherWorkouts.isEmpty &&
      (loadResult.isNotStarted || loadResult.isPending || historyResult.isPending);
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
    Map<String, List<HomeFeaturedExercise>>? featuredExercises,
    DateTime? selectedDate,
    DateTime? calendarStart,
    Option<HomeLiveWorkout>? live,
    bool? liveFailed,
    Map<String, Workout>? awaitingHistory,
    FutureResult<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>>? historyResult,
  }) => HomePresentationViewState(
    live: live ?? this.live,
    liveFailed: liveFailed ?? this.liveFailed,
    loadResult: loadResult ?? this.loadResult,
    createResult: createResult ?? this.createResult,
    completedStats: completedStats ?? this.completedStats,
    featuredExercises: featuredExercises ?? this.featuredExercises,
    calendarStart: calendarStart ?? this.calendarStart,
    selectedDate: selectedDate ?? this.selectedDate,
    historyResult: historyResult ?? this.historyResult,
    awaitingHistory: awaitingHistory ?? this.awaitingHistory,
  );
}
