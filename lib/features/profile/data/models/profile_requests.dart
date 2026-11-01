import 'package:fitai/core/data/jsonable.dart';

class SaveProfileRequest implements Jsonable {
  const SaveProfileRequest({
    required this.gender,
    required this.weightKg,
    this.maxPushUps,
    this.benchPressKg,
    this.squatKg,
  });

  final String gender;
  final int weightKg;
  final int? maxPushUps;
  final int? benchPressKg;
  final int? squatKg;

  @override
  Map<String, dynamic> toJson() => {
    'gender': gender,
    'weight_kg': weightKg,
    if (maxPushUps != null) 'max_push_ups': maxPushUps,
    if (benchPressKg != null) 'bench_press_kg': benchPressKg,
    if (squatKg != null) 'squat_kg': squatKg,
  };
}
