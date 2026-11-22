import 'package:fitai/core/domain/model/api_error.dart';

enum GetCatalogExerciseAlternativesFailureType { unknown }

class GetCatalogExerciseAlternativesFailure {
  const GetCatalogExerciseAlternativesFailure.unknown(this.error)
    : type = GetCatalogExerciseAlternativesFailureType.unknown;

  final GetCatalogExerciseAlternativesFailureType type;
  final ApiError error;
}
