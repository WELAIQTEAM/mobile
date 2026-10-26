import 'package:dartz/dartz.dart';

import 'package:fitai/features/profile/domain/model/profile_failure.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';

abstract class ProfileRepository {
  Future<Either<ProfileFailure, UserProfile>> getProfile();

  Future<Either<ProfileFailure, Unit>> saveProfile({
    required String gender,
    required int weightKg,
    required int maxPushUps,
    required int benchPressKg,
    required int squatKg,
  });
}
