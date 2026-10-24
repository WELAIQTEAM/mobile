import 'package:fitai/core/domain/model/displayable_error.dart';

enum HomeFailureType { profile, workouts, createWorkout }

class HomeFailure implements HasDisplayableError {
  const HomeFailure(this.type, [this.cause]);

  final HomeFailureType type;
  final Object? cause;

  @override
  DisplayableError displayableError() => DisplayableError(
    message: switch (type) {
      HomeFailureType.profile => 'Не удалось загрузить профиль.',
      HomeFailureType.workouts => 'Не удалось загрузить тренировки.',
      HomeFailureType.createWorkout => 'Не удалось создать тренировку.',
    },
  );
}
