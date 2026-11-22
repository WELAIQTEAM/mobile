import 'package:fitai/core/domain/model/api_error.dart';

enum LoadWorkoutHistoryFailureType { invalidQuery, unknown }

class LoadWorkoutHistoryFailure {
  const LoadWorkoutHistoryFailure.invalidQuery(this.error) : type = LoadWorkoutHistoryFailureType.invalidQuery;
  const LoadWorkoutHistoryFailure.unknown(this.error) : type = LoadWorkoutHistoryFailureType.unknown;

  final LoadWorkoutHistoryFailureType type;
  final ApiError error;
}
