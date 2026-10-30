import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercise_use_case.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_categories_use_case.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercises_use_case.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercise_alternatives_use_case.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/catalog/data/dio_catalog_repository.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';

void configureDependencies() {
  if (!getIt.isRegistered<GetCatalogExerciseUseCase>()) {
    getIt.registerFactory<GetCatalogExerciseUseCase>(
      () => GetCatalogExerciseUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<GetCatalogMusclesUseCase>()) {
    getIt.registerFactory<GetCatalogMusclesUseCase>(
      () => GetCatalogMusclesUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<GetCatalogCategoriesUseCase>()) {
    getIt.registerFactory<GetCatalogCategoriesUseCase>(
      () => GetCatalogCategoriesUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<GetCatalogExercisesUseCase>()) {
    getIt.registerFactory<GetCatalogExercisesUseCase>(
      () => GetCatalogExercisesUseCase(getIt()),
    );
  }
  if (!getIt.isRegistered<GetCatalogExerciseAlternativesUseCase>()) {
    getIt.registerFactory<GetCatalogExerciseAlternativesUseCase>(
      () => GetCatalogExerciseAlternativesUseCase(getIt()),
    );
  }
  if (getIt.isRegistered<CatalogRepository>()) return;
  getIt.registerLazySingleton<CatalogRepository>(
    () => DioCatalogRepository(getIt()),
  );
}
