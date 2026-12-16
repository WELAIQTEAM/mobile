import 'package:fitai/core/domain/model/api_error.dart';

enum LoadPreviousExerciseNoteFailureType { unknown }

class LoadPreviousExerciseNoteFailure {
  const LoadPreviousExerciseNoteFailure.unknown(this.error) : type = LoadPreviousExerciseNoteFailureType.unknown;

  final LoadPreviousExerciseNoteFailureType type;
  final ApiError error;
}
