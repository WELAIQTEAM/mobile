class UserProfile {
  const UserProfile({
    required this.id,
    required this.gender,
    required this.weightKg,
    required this.maxPushUps,
    required this.benchPressKg,
    required this.squatKg,
  });

  final String id;
  final String gender;
  final int weightKg;
  final int? maxPushUps;
  final int? benchPressKg;
  final int? squatKg;
}
