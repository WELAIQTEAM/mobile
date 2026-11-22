import 'package:fitai/core/domain/model/api_error.dart';

enum SaveProfileFailureType { unknown }

class SaveProfileFailure {
  const SaveProfileFailure.unknown(this.error) : type = SaveProfileFailureType.unknown;
  final SaveProfileFailureType type;
  final ApiError error;
}
