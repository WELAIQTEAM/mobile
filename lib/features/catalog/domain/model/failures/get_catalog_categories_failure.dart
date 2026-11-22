import 'package:fitai/core/domain/model/api_error.dart';

enum GetCatalogCategoriesFailureType { unknown }

class GetCatalogCategoriesFailure {
  const GetCatalogCategoriesFailure.unknown(this.error) : type = GetCatalogCategoriesFailureType.unknown;

  final GetCatalogCategoriesFailureType type;
  final ApiError error;
}
