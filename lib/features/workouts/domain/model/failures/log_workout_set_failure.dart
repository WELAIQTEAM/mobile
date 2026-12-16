import 'package:fitai/core/domain/model/api_error.dart';

enum LogWorkoutSetFailureType { unavailable, invalidMeasurements, unknown }

class LogWorkoutSetFailure {
  const LogWorkoutSetFailure.unavailable()
    : type = LogWorkoutSetFailureType.unavailable,
      error = const ApiError(type: ApiErrorType.unknown);
  const LogWorkoutSetFailure.invalidMeasurements()
    : type = LogWorkoutSetFailureType.invalidMeasurements,
      error = const ApiError(type: ApiErrorType.unknown);
  const LogWorkoutSetFailure.unknown(this.error) : type = LogWorkoutSetFailureType.unknown;
  final LogWorkoutSetFailureType type;
  final ApiError error;
}
