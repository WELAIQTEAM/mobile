import 'package:fitai/core/domain/model/api_error.dart';

enum GetExerciseByIdFailureType { unknown }

class GetExerciseByIdFailure {
  const GetExerciseByIdFailure.unknown(this.error) : type = GetExerciseByIdFailureType.unknown;

  final GetExerciseByIdFailureType type;
  final ApiError error;
}
