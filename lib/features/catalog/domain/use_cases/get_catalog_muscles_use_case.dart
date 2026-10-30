import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_muscles_failure.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';

class GetCatalogMusclesUseCase {
  const GetCatalogMusclesUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<GetCatalogMusclesFailure, List<CatalogMuscle>>> execute() =>
      _repository.muscles();
}
