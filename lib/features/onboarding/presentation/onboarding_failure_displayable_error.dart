import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_failure.dart';
import 'package:fitai/features/onboarding/first_open/domain/model/first_open_failure.dart';
import 'package:fitai/features/profile/domain/model/profile_failure.dart';

extension OnboardingFailureDisplayableError on OnboardingFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause is ProfileFailure ? (cause as ProfileFailure).cause : cause,
    message: switch (type) {
      OnboardingFailureType.readAnswers => 'Не удалось загрузить ответы анкеты.',
      OnboardingFailureType.saveAnswers => 'Не удалось сохранить ответы. Попробуйте снова.',
      OnboardingFailureType.saveProfile => 'Не удалось создать профиль. Попробуйте снова.',
    },
  );
}

extension FirstOpenFailureDisplayableError on FirstOpenFailure {
  DisplayableError displayableError() => DisplayableError(
    message: switch (type) {
      FirstOpenFailureType.readProgress => 'Не удалось прочитать прогресс знакомства с приложением.',
      FirstOpenFailureType.saveProgress => 'Не удалось сохранить прогресс знакомства с приложением.',
    },
  );
}
