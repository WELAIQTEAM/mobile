import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';

class UpdateOnboardingAnswersUseCase {
  const UpdateOnboardingAnswersUseCase();

  OnboardingAnswers selectGender(OnboardingAnswers answers, String gender) {
    if (gender != 'male' && gender != 'female') return answers;
    return answers.copyWith(gender: gender);
  }

  OnboardingAnswers setWeight(OnboardingAnswers answers, String value) {
    final weight = int.tryParse(value);
    if (weight == null || weight < 20 || weight > 400) return answers;
    return answers.copyWith(weightKg: weight);
  }

  OnboardingAnswers setStrength(
    OnboardingAnswers answers,
    String field,
    String value,
  ) {
    final amount = int.tryParse(value);
    if (amount == null || amount < 0 || amount > 1000) return answers;
    return _updateStrength(answers, field, amount);
  }

  OnboardingAnswers setUnknown(OnboardingAnswers answers, String field) =>
      _updateStrength(answers, field, null);

  OnboardingAnswers _updateStrength(
    OnboardingAnswers answers,
    String field,
    int? value,
  ) => switch (field) {
    'pushUps' => answers.copyWith(pushUps: value, clearPushUps: value == null),
    'benchPress' => answers.copyWith(
      benchPressKg: value,
      clearBenchPress: value == null,
    ),
    'squat' => answers.copyWith(squatKg: value, clearSquat: value == null),
    _ => answers,
  };
}
