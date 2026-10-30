import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';

class ProfileJsonMapper {
  const ProfileJsonMapper._();

  static UserProfile profile(Object? data) {
    final json = jsonObject(data);
    requireJsonFields(json, const ['bench_press_kg', 'max_push_ups', 'squat_kg']);
    return UserProfile(
      id: requiredString(json, 'id'),
      gender: requiredString(json, 'gender'),
      weightKg: requiredInt(json, 'weight_kg'),
      maxPushUps: json['max_push_ups'] as int?,
      benchPressKg: json['bench_press_kg'] as int?,
      squatKg: json['squat_kg'] as int?,
    );
  }
}
