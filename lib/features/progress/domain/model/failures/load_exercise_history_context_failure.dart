import 'package:fitai/core/domain/model/api_error.dart';

enum LoadExerciseHistoryContextFailureType { unknown }

class LoadExerciseHistoryContextFailure {
  const LoadExerciseHistoryContextFailure.unknown(this.error) : type = LoadExerciseHistoryContextFailureType.unknown;

  final LoadExerciseHistoryContextFailureType type;
  final ApiError error;
}
