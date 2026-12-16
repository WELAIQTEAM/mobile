import 'package:fitai/core/domain/model/api_error.dart';

enum GetProgramFailureType { unauthenticated, missing, unknown }

class GetProgramFailure {
  const GetProgramFailure.unauthenticated(this.error) : type = GetProgramFailureType.unauthenticated;
  const GetProgramFailure.missing(this.error) : type = GetProgramFailureType.missing;
  const GetProgramFailure.unknown(this.error) : type = GetProgramFailureType.unknown;
  final GetProgramFailureType type;
  final ApiError error;
}
