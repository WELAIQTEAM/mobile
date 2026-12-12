import 'package:fitai/core/domain/model/api_error.dart';

enum GetProgramFailureType { unknown }

class GetProgramFailure {
  const GetProgramFailure.unknown(this.error) : type = GetProgramFailureType.unknown;
  final GetProgramFailureType type;
  final ApiError error;
}
