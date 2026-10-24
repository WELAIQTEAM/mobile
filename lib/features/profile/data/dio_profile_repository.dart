import 'package:dartz/dartz.dart';

import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/profile/domain/model/profile_failure.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

class DioProfileRepository implements ProfileRepository {
  const DioProfileRepository(this._api);

  final DioService _api;

  @override
  Future<Either<ProfileFailure, UserProfile?>> getProfile() => _api.get(
    services: ApiServices.profiles,
    method: '/me',
    mappingFunc: (data) {
      final response = jsonObject(data);
      if (response['profile'] == null) return null;
      final profile = jsonObject(response['profile']);
      return UserProfile(
        id: requiredString(profile, 'id'),
        email: requiredString(profile, 'email'),
        displayName: requiredString(profile, 'display_name'),
      );
    },
    errorMappingFunc: (error) => ProfileFailure(ProfileFailureType.load, error),
    httpErrorMappingFunc: (error) =>
        ProfileFailure(ProfileFailureType.load, error),
  );
}
