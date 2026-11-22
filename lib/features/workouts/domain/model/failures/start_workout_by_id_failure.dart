import 'package:fitai/core/domain/model/api_error.dart';

enum StartWorkoutByIdFailureType { unknown }

class StartWorkoutByIdFailure {
  const StartWorkoutByIdFailure.unknown(this.error) : type = StartWorkoutByIdFailureType.unknown;

  final StartWorkoutByIdFailureType type;
  final ApiError error;
}
