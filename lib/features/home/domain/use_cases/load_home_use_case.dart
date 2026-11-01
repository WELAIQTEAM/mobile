import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_repository.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class LoadHomeUseCase {
  const LoadHomeUseCase(this._workouts, this._profile, this._exercises);

  final WorkoutRepository _workouts;
  final ProfileRepository _profile;
  final ExerciseRepository _exercises;

  Future<Either<HomeFailure, HomeContent>> execute() async {
    final profileResult = await _profile.getProfile();
    final profileFailure = profileResult.getFailure();
    if (profileFailure != null) {
      return failure(HomeFailure(HomeFailureType.profile, profileFailure));
    }
    const pageSize = 100;
    final workouts = <WorkoutSummary>[];
    final upcoming = <WorkoutSummary>[];
    for (final statuses in [
      const ['scheduled', 'in_progress'],
      const ['finished'],
    ]) {
      final filtered = <WorkoutSummary>[];
      while (true) {
        final result = await _workouts.list(
          status: statuses,
          limit: pageSize,
          offset: filtered.length,
        );
        final workoutFailure = result.getFailure();
        if (workoutFailure != null) {
          return failure(HomeFailure(HomeFailureType.workouts, workoutFailure));
        }
        final page = result.getSuccess()!;
        filtered.addAll(page);
        if (page.length < pageSize) break;
      }
      workouts.addAll(filtered);
      upcoming.addAll(filtered.where((item) => item.status == 'scheduled' || item.status == 'in_progress'));
    }
    upcoming.sort((a, b) {
      if (a.status == 'in_progress' && b.status != 'in_progress') return -1;
      if (a.status != 'in_progress' && b.status == 'in_progress') return 1;
      return (a.scheduledDate ?? DateTime(9999)).compareTo(
        b.scheduledDate ?? DateTime(9999),
      );
    });
    final next = upcoming.isEmpty ? null : upcoming.first;
    final last = _lastWorkout(workouts);
    Workout? plan;
    Exercise? firstExercise;
    if (next != null) {
      plan = (await _workouts.getById(next.id)).getSuccess();
      if (plan != null && plan.plan.isNotEmpty) {
        final ordered = [...plan.plan]..sort((a, b) => a.position.compareTo(b.position));
        firstExercise = (await _exercises.getById(
          ordered.first.exerciseId,
        )).getSuccess();
      }
    }
    return success(
      HomeContent(
        userName: '',
        workouts: List.unmodifiable(workouts),
        upcomingWorkouts: List.unmodifiable(upcoming),
        lastWorkout: last,
        upcomingPlan: plan,
        firstExercise: firstExercise,
      ),
    );
  }

  WorkoutSummary? _lastWorkout(List<WorkoutSummary> workouts) {
    final finished = workouts.where((item) => item.status == 'finished').toList()
      ..sort(
        (a, b) => (b.finishedAt ?? DateTime.utc(1970)).compareTo(a.finishedAt ?? DateTime.utc(1970)),
      );
    return finished.isEmpty ? null : finished.first;
  }
}
