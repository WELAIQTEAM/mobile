import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_failure.dart';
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
