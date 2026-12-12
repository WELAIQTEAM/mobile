import 'package:fitai/core/domain/model/api_error.dart';

enum ReplaceProgramFailureType { unknown }

class ReplaceProgramFailure {
  const ReplaceProgramFailure.unknown(this.error) : type = ReplaceProgramFailureType.unknown;
  final ReplaceProgramFailureType type;
  final ApiError error;
}
