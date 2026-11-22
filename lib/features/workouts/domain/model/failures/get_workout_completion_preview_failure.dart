import 'package:fitai/core/domain/model/api_error.dart';

enum GetWorkoutCompletionPreviewFailureType { unknown }

class GetWorkoutCompletionPreviewFailure {
  const GetWorkoutCompletionPreviewFailure.unknown(this.error) : type = GetWorkoutCompletionPreviewFailureType.unknown;

  final GetWorkoutCompletionPreviewFailureType type;
  final ApiError error;
}
