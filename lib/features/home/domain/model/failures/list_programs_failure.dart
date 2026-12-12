import 'package:fitai/core/domain/model/api_error.dart';

enum ListProgramsFailureType { unknown }

class ListProgramsFailure {
  const ListProgramsFailure.unknown(this.error) : type = ListProgramsFailureType.unknown;
  final ListProgramsFailureType type;
  final ApiError error;
}
