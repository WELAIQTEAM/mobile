import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_categories_failure.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';

class GetCatalogCategoriesUseCase {
  const GetCatalogCategoriesUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<GetCatalogCategoriesFailure, List<CatalogCategory>>> execute() => _repository.categories();
}
