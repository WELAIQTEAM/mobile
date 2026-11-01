import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';

class UpdateOnboardingStrengthUseCase {
  const UpdateOnboardingStrengthUseCase();

  OnboardingAnswers execute(
    OnboardingAnswers answers,
    String field,
    String? value,
  ) {
    final input = value?.trim();
    final amount = input == null || input.isEmpty ? null : int.tryParse(input);
    if (input != null && input.isNotEmpty && (amount == null || amount < 0 || amount > 1000)) {
      return answers;
    }
    return switch (field) {
      'pushUps' => answers.copyWith(
        pushUps: amount,
        clearPushUps: amount == null,
      ),
      'benchPress' => answers.copyWith(
        benchPressKg: amount,
        clearBenchPress: amount == null,
      ),
      'squat' => answers.copyWith(squatKg: amount, clearSquat: amount == null),
      _ => answers,
    };
  }
}
