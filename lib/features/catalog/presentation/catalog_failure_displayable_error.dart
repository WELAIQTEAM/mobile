import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercise_alternatives_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercise_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_exercises_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_muscles_failure.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_categories_failure.dart';

extension GetCatalogExerciseAlternativesFailureDisplay on GetCatalogExerciseAlternativesFailure {
  DisplayableError displayableError() => switch (type) {
    GetCatalogExerciseAlternativesFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}

extension GetCatalogExerciseFailureDisplay on GetCatalogExerciseFailure {
  DisplayableError displayableError() => switch (type) {
    GetCatalogExerciseFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}

extension GetCatalogExercisesFailureDisplay on GetCatalogExercisesFailure {
  DisplayableError displayableError() => switch (type) {
    GetCatalogExercisesFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}

extension GetCatalogMusclesFailureDisplay on GetCatalogMusclesFailure {
  DisplayableError displayableError() => switch (type) {
    GetCatalogMusclesFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}

extension GetCatalogCategoriesFailureDisplay on GetCatalogCategoriesFailure {
  DisplayableError displayableError() => switch (type) {
    GetCatalogCategoriesFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
