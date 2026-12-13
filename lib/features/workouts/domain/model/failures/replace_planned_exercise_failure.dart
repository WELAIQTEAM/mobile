import 'package:fitai/core/domain/model/api_error.dart';

enum ReplacePlannedExerciseFailureType { missingTemplate, hasSets, incompatible, unknown }

class ReplacePlannedExerciseFailure {
  const ReplacePlannedExerciseFailure.missingTemplate(this.error)
    : type = ReplacePlannedExerciseFailureType.missingTemplate;
  const ReplacePlannedExerciseFailure.hasSets(this.error) : type = ReplacePlannedExerciseFailureType.hasSets;
  const ReplacePlannedExerciseFailure.incompatible(this.error) : type = ReplacePlannedExerciseFailureType.incompatible;
  const ReplacePlannedExerciseFailure.unknown(this.error) : type = ReplacePlannedExerciseFailureType.unknown;

  final ReplacePlannedExerciseFailureType type;
  final ApiError error;
}
