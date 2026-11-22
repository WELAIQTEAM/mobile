import 'package:fitai/core/domain/model/api_error.dart';

enum LogWorkoutSetFailureType { unknown }

class LogWorkoutSetFailure {
  const LogWorkoutSetFailure.unknown(this.error) : type = LogWorkoutSetFailureType.unknown;
  final LogWorkoutSetFailureType type;
  final ApiError error;
}
