import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';

abstract class CatalogRepository {
  Future<Either<dynamic, Exercise>> exercise(String exerciseId);
  Future<Either<dynamic, List<CatalogMuscle>>> muscles();
  Future<Either<dynamic, List<CatalogCategory>>> categories();
  Future<Either<dynamic, List<CatalogExerciseSummary>>> exercises({
    String? query,
    int? categoryId,
    int? muscleId,
    String? measurementType,
    int limit = 50,
    int offset = 0,
  });
  Future<Either<dynamic, List<CatalogExerciseAlternative>>> alternatives(
    String exerciseId,
  );
}
