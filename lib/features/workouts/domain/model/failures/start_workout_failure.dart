import 'package:fitai/core/domain/model/api_error.dart';

enum StartWorkoutFailureType { alreadyStarted, unknown }

class StartWorkoutFailure {
  const StartWorkoutFailure.alreadyStarted()
    : type = StartWorkoutFailureType.alreadyStarted,
      error = const ApiError(type: ApiErrorType.unknown);
  const StartWorkoutFailure.unknown(this.error) : type = StartWorkoutFailureType.unknown;

  final StartWorkoutFailureType type;
  final ApiError error;
}
