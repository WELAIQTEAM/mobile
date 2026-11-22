import 'package:fitai/core/domain/model/api_error.dart';

enum UpdateRestSecondsFailureType { unknown }

class UpdateRestSecondsFailure {
  const UpdateRestSecondsFailure.unknown(this.error) : type = UpdateRestSecondsFailureType.unknown;

  final UpdateRestSecondsFailureType type;
  final ApiError error;
}
