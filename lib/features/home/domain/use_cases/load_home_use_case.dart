import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:dartz/dartz.dart';

import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/home/domain/model/home_live_workout.dart';

class LoadHomeUseCase {
  const LoadHomeUseCase(this._workouts, [this._musclesUseCase]);

  final WorkoutRepository _workouts;

  final GetCatalogMusclesUseCase? _musclesUseCase;

  Future<Either<HomeFailure, Option<HomeLiveWorkout>>> live() async {
    final list = await _workouts.list(status: const ['in_progress'], limit: 1);
    final failure = list.getFailure();
    if (failure != null) return left(HomeFailure(HomeFailureType.workouts, failure));
    final workout = list.getSuccess()?.where((w) => w.status == 'in_progress').firstOrNull;
    if (workout == null) return right(none());
    final ids = workout.muscleIdsByEngagement;
    final muscles = ids.isEmpty ? null : await _musclesUseCase?.execute();
    final names = {for (final m in muscles?.getSuccess() ?? []) m.id: m.name};
    return right(some(HomeLiveWorkout(workout, muscles: ids.map((id) => names[id]).whereType<String>().toList())));
  }

  Future<Either<HomeFailure, HomeContent>> loadMonth(DateTime month) async {
    final workouts = <Workout>[];
    while (true) {
      final result = await _workouts.list(
        status: const ['scheduled', 'in_progress'],
        scheduledFrom: DateTime(month.year, month.month),
        scheduledTo: DateTime(month.year, month.month + 1, 0),
        limit: 100,
        offset: workouts.length,
      );
      final error = result.getFailure();
      if (error != null) return left(HomeFailure(HomeFailureType.workouts, error));
      final page = result.getSuccess()!;
      workouts.addAll(page);
      if (page.length < 100) return right(HomeContent(workouts: List.unmodifiable(workouts)));
    }
  }

  Future<Either<HomeFailure, HomeContent>> execute({required DateTime weekStart}) async {
    final result = await _workouts.list(
      status: const ['scheduled', 'in_progress'],
      scheduledFrom: weekStart,
      scheduledTo: DateTime(weekStart.year, weekStart.month, weekStart.day + 6),
      limit: 100,
    );
    return result
        .leftMap((error) => HomeFailure(HomeFailureType.workouts, error))
        .map((workouts) => HomeContent(workouts: List.unmodifiable(workouts)));
  }
}
