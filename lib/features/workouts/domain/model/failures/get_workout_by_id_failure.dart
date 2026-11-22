import 'package:fitai/core/domain/model/api_error.dart';

enum GetWorkoutByIdFailureType { unknown }

class GetWorkoutByIdFailure {
  const GetWorkoutByIdFailure.unknown(this.error) : type = GetWorkoutByIdFailureType.unknown;

  final GetWorkoutByIdFailureType type;
  final ApiError error;
}
