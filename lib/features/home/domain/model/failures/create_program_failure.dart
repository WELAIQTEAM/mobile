import 'package:fitai/core/domain/model/api_error.dart';

enum CreateProgramFailureType { unknown }

class CreateProgramFailure {
  const CreateProgramFailure.unknown(this.error) : type = CreateProgramFailureType.unknown;
  final CreateProgramFailureType type;
  final ApiError error;
}
