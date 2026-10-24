class OnboardingAnswers {
  const OnboardingAnswers({
    this.gender = 'male',
    this.weightKg = 78,
    this.pushUps,
    this.benchPressKg,
    this.squatKg,
  });

  final String gender;
  final int weightKg;
  final int? pushUps;
  final int? benchPressKg;
  final int? squatKg;

  OnboardingAnswers copyWith({
    String? gender,
    int? weightKg,
    int? pushUps,
    int? benchPressKg,
    int? squatKg,
    bool clearPushUps = false,
    bool clearBenchPress = false,
    bool clearSquat = false,
  }) => OnboardingAnswers(
    gender: gender ?? this.gender,
    weightKg: weightKg ?? this.weightKg,
    pushUps: clearPushUps ? null : pushUps ?? this.pushUps,
    benchPressKg: clearBenchPress ? null : benchPressKg ?? this.benchPressKg,
    squatKg: clearSquat ? null : squatKg ?? this.squatKg,
  );
}
