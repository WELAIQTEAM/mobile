import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';

extension HomeFailureDisplayableError on HomeFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: switch (type) {
      HomeFailureType.profile => 'Не удалось загрузить профиль.',
      HomeFailureType.workouts => 'Не удалось загрузить тренировки.',
    },
  );
}
