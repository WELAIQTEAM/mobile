import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';

class SelectOnboardingGenderUseCase {
  const SelectOnboardingGenderUseCase();

  OnboardingAnswers execute(OnboardingAnswers answers, String gender) {
    if (gender != 'male' && gender != 'female') return answers;
    return answers.copyWith(gender: gender);
  }
}
