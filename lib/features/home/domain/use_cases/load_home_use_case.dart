import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class LoadHomeUseCase {
  const LoadHomeUseCase(this._workouts);

  final WorkoutRepository _workouts;

  Future<Either<HomeFailure, HomeContent>> execute() async {
    const pageSize = 100;
    final workouts = <WorkoutSummary>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    while (true) {
      final result = await _workouts.list(
        scheduledFrom: today,
        limit: pageSize,
        offset: workouts.length,
      );
      final workoutFailure = result.getFailure();
      if (workoutFailure != null) {
        return failure(HomeFailure(HomeFailureType.workouts, workoutFailure));
      }
      final page = result.getSuccess()!;
      workouts.addAll(page);
      if (page.length < pageSize) break;
    }
    return success(HomeContent(workouts: List.unmodifiable(workouts)));
  }
}
