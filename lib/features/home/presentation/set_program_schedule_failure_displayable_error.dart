import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/home/domain/model/failures/set_program_schedule_failure.dart';

extension SetProgramScheduleFailureDisplay on SetProgramScheduleFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      SetProgramScheduleFailureType.programMissing => 'Программа недоступна.',
      SetProgramScheduleFailureType.programClosed => 'Программа закрыта. Изменить расписание нельзя.',
      SetProgramScheduleFailureType.invalidSchedule => 'Проверьте дни недели и шаблоны в расписании.',
      SetProgramScheduleFailureType.unknown => 'Не удалось сохранить расписание.',
    },
  );
}
