import 'package:fitai/core/domain/model/api_error.dart';

enum FinishWorkoutFailureType { unknown }

class FinishWorkoutFailure {
  const FinishWorkoutFailure.unknown(this.error) : type = FinishWorkoutFailureType.unknown;

  final FinishWorkoutFailureType type;
  final ApiError error;
}
