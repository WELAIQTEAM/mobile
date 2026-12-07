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
    if (failure != null) return left(HomeFailure(HomeFailureType.workouts, failure.error));
    final workout = list.getSuccess()?.where((w) => w.status == 'in_progress').firstOrNull;
    if (workout == null) return right(none());
    final ids = workout.muscleIdsByEngagement;
    final muscles = ids.isEmpty ? null : await _musclesUseCase?.execute();
    final names = {for (final m in muscles?.getSuccess() ?? []) m.id: m.name};
    return right(some(HomeLiveWorkout(workout, muscles: ids.map((id) => names[id]).whereType<String>().toList())));
  }

  Future<Either<HomeFailure, HomeContent>> loadMonth(DateTime month, {bool includeFinished = false}) => _plans(
    statuses: ['scheduled', 'in_progress', if (includeFinished) 'finished'],
    from: DateTime(month.year, month.month),
    to: DateTime(month.year, month.month + 1, 0),
  );

  Future<Either<HomeFailure, HomeContent>> execute({String? programId, required DateTime weekStart}) => _plans(
    includeMuscles: true,
    programId: programId,
    from: weekStart,
    to: DateTime(weekStart.year, weekStart.month, weekStart.day + 6),
  );

  static const availablePageSize = 10;

  Future<Either<HomeFailure, List<Workout>>> availablePage(String programId, int offset) async {
    final result = await _workouts.list(
      programId: programId,
      status: const ['scheduled', 'in_progress'],
      limit: availablePageSize,
      offset: offset,
    );
    return result.leftMap((failure) => HomeFailure(HomeFailureType.workouts, failure.error));
  }

  Future<Either<HomeFailure, HomeContent>> _plans({
    List<String> statuses = const ['scheduled', 'in_progress'],
    bool includeMuscles = false,
    String? programId,
    DateTime? from,
    DateTime? to,
  }) async {
    final result = await _workouts.listPages(
      programId: programId,
      status: statuses,
      scheduledFrom: from,
      scheduledTo: to,
    );
    final catalog = includeMuscles && result.isRight() ? await _musclesUseCase?.execute() : null;
    final names = <int, String>{for (final m in catalog?.getSuccess() ?? []) m.id: m.name};
    return result.fold(
      (failure) => left(HomeFailure(HomeFailureType.workouts, failure.error)),
      (items) => right(HomeContent(workouts: List.unmodifiable(items), muscleNames: names)),
    );
  }
}
