import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';

abstract class HomeViewState {
  DateTime get calendarStart;
  DateTime get selectedDate;
  List<WorkoutSummary> get selectedWorkouts;
  FutureResult<Either<GetWorkoutByIdFailure, Workout>>? workoutDetails(String id);
  bool get isLoading;
  bool get canRetryLoad;
}

class HomePresentationViewState implements HomeViewState {
  const HomePresentationViewState({
    required this.loadResult,
    required this.createResult,
    required this.calendarStart,
    required this.selectedDate,
    required this.details,
  });

  factory HomePresentationViewState.initial(HomeInitialParams params) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return HomePresentationViewState(
      loadResult: const FutureResult<Either<HomeFailure, HomeContent>>.empty(),
      createResult: const FutureResult<Either<HomeFailure, Workout>>.empty(),
      calendarStart: today,
      selectedDate: today,
      details: const {},
    );
  }

  final FutureResult<Either<HomeFailure, HomeContent>> loadResult;
  final FutureResult<Either<HomeFailure, Workout>> createResult;
  @override
  final DateTime calendarStart;
  @override
  final DateTime selectedDate;
  final Map<String, FutureResult<Either<GetWorkoutByIdFailure, Workout>>> details;

  @override
  FutureResult<Either<GetWorkoutByIdFailure, Workout>>? workoutDetails(String id) => details[id];

  @override
  List<WorkoutSummary> get selectedWorkouts =>
      (loadResult.result?.getSuccess()?.workouts ?? const <WorkoutSummary>[]).where((workout) {
        final date = workout.scheduledDate;
        return date != null &&
            date.year == selectedDate.year &&
            date.month == selectedDate.month &&
            date.day == selectedDate.day;
      }).toList(growable: false);
  @override
  bool get isLoading => loadResult.isNotStarted || loadResult.isPending;
  bool get isCreating => createResult.isPending;
  @override
  bool get canRetryLoad => loadResult.isRejected || loadResult.result?.isFailure == true;

  HomePresentationViewState copyWith({
    FutureResult<Either<HomeFailure, HomeContent>>? loadResult,
    FutureResult<Either<HomeFailure, Workout>>? createResult,
    DateTime? selectedDate,
    Map<String, FutureResult<Either<GetWorkoutByIdFailure, Workout>>>? details,
  }) => HomePresentationViewState(
    loadResult: loadResult ?? this.loadResult,
    createResult: createResult ?? this.createResult,
    calendarStart: calendarStart,
    selectedDate: selectedDate ?? this.selectedDate,
    details: details ?? this.details,
  );
}
