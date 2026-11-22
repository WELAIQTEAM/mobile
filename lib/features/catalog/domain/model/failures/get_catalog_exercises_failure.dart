import 'package:fitai/core/domain/model/api_error.dart';

enum GetCatalogExercisesFailureType { unknown }

class GetCatalogExercisesFailure {
  const GetCatalogExercisesFailure.unknown(this.error) : type = GetCatalogExercisesFailureType.unknown;

  final GetCatalogExercisesFailureType type;
  final ApiError error;
}
