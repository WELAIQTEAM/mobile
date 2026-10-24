import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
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
    final userName = profileResult.getSuccess()?.displayName ?? '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcomingResult = await _workouts.list(
      status: 'scheduled',
      scheduledFrom: today,
      limit: 100,
    );
    final upcomingFailure = upcomingResult.getFailure();
    if (upcomingFailure != null) {
      return failure(HomeFailure(HomeFailureType.workouts, upcomingFailure));
    }
    final upcoming = [...upcomingResult.getSuccess()!]
      ..sort(
        (a, b) => (a.scheduledDate ?? DateTime(9999)).compareTo(
          b.scheduledDate ?? DateTime(9999),
        ),
      );

    final finishedResult = await _workouts.list(status: 'finished', limit: 100);
    // Recent history enriches the home screen; future plans remain usable if it fails.
    final workouts = <WorkoutSummary>[
      ...upcoming,
      ...?finishedResult.getSuccess(),
    ];
    final next = upcoming.isEmpty ? null : upcoming.first;
    final last = _lastWorkout(workouts);
    Workout? plan;
    Exercise? firstExercise;
    if (next != null) {
      plan = (await _workouts.getById(next.id)).getSuccess();
      if (plan != null && plan.plan.isNotEmpty) {
        final ordered = [...plan.plan]
          ..sort((a, b) => a.position.compareTo(b.position));
        firstExercise = (await _exercises.getById(
          ordered.first.exerciseId,
        )).getSuccess();
      }
    }
    return success(
      HomeContent(
        userName: userName,
        workouts: List.unmodifiable(workouts),
        upcomingWorkouts: List.unmodifiable(upcoming),
        lastWorkout: last,
        upcomingPlan: plan,
        firstExercise: firstExercise,
      ),
    );
  }

  WorkoutSummary? _lastWorkout(List<WorkoutSummary> workouts) {
    final finished =
        workouts.where((item) => item.status == 'finished').toList()..sort(
          (a, b) => (b.finishedAtMs ?? 0).compareTo(a.finishedAtMs ?? 0),
        );
    return finished.isEmpty ? null : finished.first;
  }
}
