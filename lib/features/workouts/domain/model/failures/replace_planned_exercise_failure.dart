import 'package:fitai/core/domain/model/api_error.dart';

enum ReplacePlannedExerciseFailureType { unknown }

class ReplacePlannedExerciseFailure {
  const ReplacePlannedExerciseFailure.unknown(this.error) : type = ReplacePlannedExerciseFailureType.unknown;

  final ReplacePlannedExerciseFailureType type;
  final ApiError error;
}
