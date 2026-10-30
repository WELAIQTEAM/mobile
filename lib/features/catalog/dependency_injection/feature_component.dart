import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/catalog/data/dio_catalog_repository.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';

void configureDependencies() {
  if (getIt.isRegistered<CatalogRepository>()) return;
  getIt.registerLazySingleton<CatalogRepository>(() => DioCatalogRepository(getIt()));
}
