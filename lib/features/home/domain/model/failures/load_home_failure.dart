import 'package:fitai/core/domain/model/api_error.dart';

enum LoadHomeFailureType { profile, workouts, programMissing, unknown }

class LoadHomeFailure {
  const LoadHomeFailure.profile(this.error) : type = LoadHomeFailureType.profile;
  const LoadHomeFailure.workouts(this.error) : type = LoadHomeFailureType.workouts;
  const LoadHomeFailure.programMissing(this.error) : type = LoadHomeFailureType.programMissing;
  const LoadHomeFailure.unknown(this.error) : type = LoadHomeFailureType.unknown;

  final LoadHomeFailureType type;
  final ApiError error;
}
