import 'package:fitai/core/domain/model/displayable_error.dart';

enum OnboardingFailureType { readAnswers, readCompletion, saveAnswers }

class OnboardingFailure implements HasDisplayableError {
  const OnboardingFailure(this.type, [this.cause]);

  final OnboardingFailureType type;
  final Object? cause;

  @override
  DisplayableError displayableError() => DisplayableError(
    message: switch (type) {
      OnboardingFailureType.readAnswers =>
        'Не удалось загрузить ответы анкеты.',
      OnboardingFailureType.readCompletion =>
        'Не удалось проверить состояние анкеты.',
      OnboardingFailureType.saveAnswers =>
        'Не удалось сохранить ответы. Попробуйте снова.',
    },
  );
}
