import 'package:fitai/core/domain/model/api_error.dart';

enum CheckActiveProgramFailureType { unknown }

class CheckActiveProgramFailure {
  const CheckActiveProgramFailure.unknown(this.error) : type = CheckActiveProgramFailureType.unknown;
  final CheckActiveProgramFailureType type;
  final ApiError error;
}
