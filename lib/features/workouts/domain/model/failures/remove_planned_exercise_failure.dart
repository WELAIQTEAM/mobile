import 'package:fitai/core/domain/model/api_error.dart';

enum RemovePlannedExerciseFailureType { notFound, hasPerformedSets, unknown }

class RemovePlannedExerciseFailure {
  const RemovePlannedExerciseFailure.notFound(this.error) : type = RemovePlannedExerciseFailureType.notFound;
  const RemovePlannedExerciseFailure.hasPerformedSets(this.error)
    : type = RemovePlannedExerciseFailureType.hasPerformedSets;
  const RemovePlannedExerciseFailure.unknown(this.error) : type = RemovePlannedExerciseFailureType.unknown;

  final RemovePlannedExerciseFailureType type;
  final ApiError error;
}
