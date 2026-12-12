import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercise_use_case.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_live_workout.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class LoadHomeUseCase {
  LoadHomeUseCase(this._workouts, [this._musclesUseCase, this._programs, this._catalog]);
  final ProgramRepository? _programs;
  final GetCatalogExerciseUseCase? _catalog;
  Future<Map<int, String>>? _muscleNames;
  Future<Map<int, String>> _names() => _muscleNames ??= () async {
    final result = await _musclesUseCase?.execute();
    if (result == null || result.isLeft()) _muscleNames = null;
    return <int, String>{for (final m in result?.getSuccess() ?? []) m.id: m.name};
  }();
  final _exercises = <String, Future<Exercise>>{};

  Future<Exercise> _exercise(String id) => _exercises.putIfAbsent(id, () async {
    final result = await _catalog!.execute(id);
    return result.fold((failure) {
      _exercises.remove(id);
      throw LoadHomeFailure.workouts(failure.error);
    }, (exercise) => exercise);
  });

  final WorkoutRepository _workouts;

  final GetCatalogMusclesUseCase? _musclesUseCase;

  Future<Either<LoadHomeFailure, Option<HomeLiveWorkout>>> live() async {
    final list = await _workouts.list(status: const ['in_progress'], limit: 1);
    final failure = list.getFailure();
    if (failure != null) return left(LoadHomeFailure.workouts(failure.error));
    final workout = list.getSuccess()?.where((w) => w.status == 'in_progress').firstOrNull;
    if (workout == null) return right(none());
    final ids = workout.muscleIdsByEngagement;
    final names = ids.isEmpty ? const <int, String>{} : await _names();
    return right(some(HomeLiveWorkout(workout, muscles: ids.map((id) => names[id]).whereType<String>().toList())));
  }

  Future<Either<LoadHomeFailure, HomeContent>> execute({String? programId, required DateTime date}) async {
    if (programId == null) return right(const HomeContent(workouts: []));
    final result = await _programs!.preview(programId, date);
    return result.fold((failure) async => left(failure), (preview) async {
      final ids = {
        for (final t in preview.templates)
          for (final row in t.plan) row.exerciseId,
      };
      try {
        final catalog = {for (final e in await Future.wait(ids.map(_exercise))) e.id: e};
        final templates = [
          for (final t in preview.templates)
            t.forDisplay(
              catalog: [for (final row in t.plan) catalog[row.exerciseId]!],
              day: preview.recommendedId == t.id ? preview.date : null,
            ),
        ];
        final names = ids.isEmpty ? const <int, String>{} : await _names();
        return right(
          HomeContent(
            workouts: const [],
            templates: List.unmodifiable(templates),
            date: preview.date,
            recommendedId: preview.recommendedId,
            muscleNames: names,
          ),
        );
      } on LoadHomeFailure catch (error) {
        return left(error);
      }
    });
  }
}
