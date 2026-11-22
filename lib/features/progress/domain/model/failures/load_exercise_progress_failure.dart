import 'package:fitai/core/domain/model/api_error.dart';

enum LoadExerciseProgressFailureType { unknown }

class LoadExerciseProgressFailure {
  const LoadExerciseProgressFailure.unknown(this.error) : type = LoadExerciseProgressFailureType.unknown;

  final LoadExerciseProgressFailureType type;
  final ApiError error;
}
