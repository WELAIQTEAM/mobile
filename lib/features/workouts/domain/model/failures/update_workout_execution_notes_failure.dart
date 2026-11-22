import 'package:fitai/core/domain/model/api_error.dart';

enum UpdateWorkoutExecutionNotesFailureType { unknown }

class UpdateWorkoutExecutionNotesFailure {
  const UpdateWorkoutExecutionNotesFailure.unknown(this.error) : type = UpdateWorkoutExecutionNotesFailureType.unknown;

  final UpdateWorkoutExecutionNotesFailureType type;
  final ApiError error;
}
