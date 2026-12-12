import 'package:fitai/core/domain/model/api_error.dart';

enum ActivateProgramFailureType { unknown }

class ActivateProgramFailure {
  const ActivateProgramFailure.unknown(this.error) : type = ActivateProgramFailureType.unknown;
  final ActivateProgramFailureType type;
  final ApiError error;
}
