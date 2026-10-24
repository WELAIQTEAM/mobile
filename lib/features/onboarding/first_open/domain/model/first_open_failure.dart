import 'package:fitai/core/domain/model/displayable_error.dart';

enum FirstOpenFailureType { readProgress, saveProgress }

class FirstOpenFailure implements HasDisplayableError {
  const FirstOpenFailure(this.type, [this.cause]);

  final FirstOpenFailureType type;
  final Object? cause;

  @override
  DisplayableError displayableError() => DisplayableError(
    message: switch (type) {
      FirstOpenFailureType.readProgress =>
        'Не удалось прочитать прогресс знакомства с приложением.',
      FirstOpenFailureType.saveProgress =>
        'Не удалось сохранить прогресс знакомства с приложением.',
    },
  );
}
