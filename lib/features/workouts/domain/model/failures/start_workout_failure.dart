import 'package:fitai/core/domain/model/api_error.dart';

enum StartWorkoutFailureType {
  alreadyStarted,
  inProgress,
  missingTemplate,
  programState,
  programDate,
  invalidEdits,
  keyConflict,
  unknown,
}

class StartWorkoutFailure {
  const StartWorkoutFailure.alreadyStarted()
    : keepPending = false,
      workoutId = null,
      type = StartWorkoutFailureType.alreadyStarted,
      error = const ApiError(type: ApiErrorType.unknown);
  const StartWorkoutFailure.inProgress(this.error, String id)
    : keepPending = false,
      workoutId = id,
      type = StartWorkoutFailureType.inProgress;
  const StartWorkoutFailure.missingTemplate(this.error)
    : keepPending = false,
      type = StartWorkoutFailureType.missingTemplate,
      workoutId = null;
  const StartWorkoutFailure.programState(this.error)
    : keepPending = false,
      type = StartWorkoutFailureType.programState,
      workoutId = null;
  const StartWorkoutFailure.programDate(this.error)
    : keepPending = false,
      type = StartWorkoutFailureType.programDate,
      workoutId = null;
  final String? workoutId;
  const StartWorkoutFailure.invalidEdits(this.error)
    : workoutId = null,
      type = StartWorkoutFailureType.invalidEdits,
      keepPending = false;
  const StartWorkoutFailure.keyConflict(this.error)
    : workoutId = null,
      type = StartWorkoutFailureType.keyConflict,
      keepPending = false;
  final bool keepPending;
  const StartWorkoutFailure.unknown(this.error, {this.keepPending = true})
    : workoutId = null,
      type = StartWorkoutFailureType.unknown;

  final StartWorkoutFailureType type;
  final ApiError error;
}
