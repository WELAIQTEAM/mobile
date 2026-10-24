import 'package:dartz/dartz.dart';

import 'package:fitai/features/profile/domain/model/profile_failure.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';

abstract class ProfileRepository {
  Future<Either<ProfileFailure, UserProfile?>> getProfile();
}
