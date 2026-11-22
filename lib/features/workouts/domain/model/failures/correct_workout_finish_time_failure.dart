import 'package:fitai/core/domain/model/api_error.dart';

enum CorrectWorkoutFinishTimeFailureType { unknown }

class CorrectWorkoutFinishTimeFailure {
  const CorrectWorkoutFinishTimeFailure.unknown(this.error) : type = CorrectWorkoutFinishTimeFailureType.unknown;

  final CorrectWorkoutFinishTimeFailureType type;
  final ApiError error;
}
