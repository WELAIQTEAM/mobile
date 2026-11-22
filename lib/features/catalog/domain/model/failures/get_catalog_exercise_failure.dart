import 'package:fitai/core/domain/model/api_error.dart';

enum GetCatalogExerciseFailureType { unknown }

class GetCatalogExerciseFailure {
  const GetCatalogExerciseFailure.unknown(this.error) : type = GetCatalogExerciseFailureType.unknown;

  final GetCatalogExerciseFailureType type;
  final ApiError error;
}
