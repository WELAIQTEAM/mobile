import 'package:fitai/core/domain/model/api_error.dart';

enum GetCatalogMusclesFailureType { unknown }

class GetCatalogMusclesFailure {
  const GetCatalogMusclesFailure.unknown(this.error) : type = GetCatalogMusclesFailureType.unknown;

  final GetCatalogMusclesFailureType type;
  final ApiError error;
}
