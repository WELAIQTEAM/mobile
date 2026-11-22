import 'package:fitai/core/domain/model/api_error.dart';

enum ReplaceWorkoutPlanFailureType { unknown }

class ReplaceWorkoutPlanFailure {
  const ReplaceWorkoutPlanFailure.unknown(this.error) : type = ReplaceWorkoutPlanFailureType.unknown;

  final ReplaceWorkoutPlanFailureType type;
  final ApiError error;
}
