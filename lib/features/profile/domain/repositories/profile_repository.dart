import 'package:dartz/dartz.dart';

import 'package:fitai/features/profile/domain/model/failures/get_profile_failure.dart';
import 'package:fitai/features/profile/domain/model/failures/save_profile_failure.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';

abstract class ProfileRepository {
  Future<Either<GetProfileFailure, UserProfile>> getProfile();

  Future<Either<SaveProfileFailure, String>> saveProfile({
    required String gender,
    required int weightKg,
    int? maxPushUps,
    int? benchPressKg,
    int? squatKg,
  });
}
