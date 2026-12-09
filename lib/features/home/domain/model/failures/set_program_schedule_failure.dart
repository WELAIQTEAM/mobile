import 'package:fitai/core/domain/model/api_error.dart';

enum SetProgramScheduleFailureType { programMissing, programClosed, invalidSchedule, unknown }

class SetProgramScheduleFailure {
  const SetProgramScheduleFailure.programMissing(this.error) : type = SetProgramScheduleFailureType.programMissing;
  const SetProgramScheduleFailure.programClosed(this.error) : type = SetProgramScheduleFailureType.programClosed;
  const SetProgramScheduleFailure.invalidSchedule(this.error) : type = SetProgramScheduleFailureType.invalidSchedule;
  const SetProgramScheduleFailure.unknown(this.error) : type = SetProgramScheduleFailureType.unknown;

  final SetProgramScheduleFailureType type;
  final ApiError error;
}
