import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';

class UpdateOnboardingWeightUseCase {
  const UpdateOnboardingWeightUseCase();

  OnboardingAnswers execute(OnboardingAnswers answers, String value) {
    final weight = int.tryParse(value);
    if (weight == null || weight < 20 || weight > 400) return answers;
    return answers.copyWith(weightKg: weight);
  }
}
