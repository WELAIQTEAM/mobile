import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercise_alternatives_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercises_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_categories_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_muscles_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';

abstract class CatalogRepository {
  Future<Either<GetCatalogExerciseFailure, Exercise>> exercise(
    String exerciseId,
  );
  Future<Either<GetCatalogMusclesFailure, List<CatalogMuscle>>> muscles();
  Future<Either<GetCatalogCategoriesFailure, List<CatalogCategory>>>
  categories();
  Future<Either<GetCatalogExercisesFailure, List<CatalogExerciseSummary>>>
  exercises({
    String? query,
    int? categoryId,
    int? muscleId,
    String? measurementType,
    int limit = 50,
    int offset = 0,
  });
  Future<
    Either<
      GetCatalogExerciseAlternativesFailure,
      List<CatalogExerciseAlternative>
    >
  >
  alternatives(
    String exerciseId,
  );
}
