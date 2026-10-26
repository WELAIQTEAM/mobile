enum OnboardingFailureType { readAnswers, saveAnswers, saveProfile }

class OnboardingFailure {
  const OnboardingFailure(this.type, [this.cause]);

  final OnboardingFailureType type;
  final Object? cause;
}
