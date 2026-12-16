import 'package:fitai/core/domain/model/api_error.dart';

enum ListProgramsFailureType { unauthenticated, unknown }

class ListProgramsFailure {
  const ListProgramsFailure.unauthenticated(this.error) : type = ListProgramsFailureType.unauthenticated;
  const ListProgramsFailure.unknown(this.error) : type = ListProgramsFailureType.unknown;
  final ListProgramsFailureType type;
  final ApiError error;
}
