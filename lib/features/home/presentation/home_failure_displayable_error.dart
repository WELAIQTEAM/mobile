import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';

extension LoadHomeFailureDisplayableError on LoadHomeFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      LoadHomeFailureType.profile => 'Не удалось загрузить профиль.',
      LoadHomeFailureType.programMissing => 'Программа недоступна.',
      LoadHomeFailureType.unknown || LoadHomeFailureType.workouts => 'Не удалось загрузить тренировки.',
    },
  );
}
