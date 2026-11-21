import 'package:fitai/core/presentation/displayable_error.dart';

class LoadExerciseProgressFailure {
  const LoadExerciseProgressFailure(this.cause);
  final Object? cause;
  DisplayableError displayableError() =>
      const DisplayableError(message: 'Не удалось загрузить прогресс. Попробуйте ещё раз.');
}
