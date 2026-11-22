import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:fitai/features/profile/data/models/profile_requests.dart';
import 'package:fitai/features/profile/data/mappers/profile_json_mapper.dart';
import 'package:fitai/features/profile/data/mappers/saved_profile_id_json_mapper.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/features/profile/domain/model/profile_failure.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

class DioProfileRepository implements ProfileRepository {
  const DioProfileRepository(this._api);

  final DioService _api;

  @override
  Future<Either<ProfileFailure, UserProfile>> getProfile() => _api.get(
    services: ApiServices.profiles,
    method: '/me',
    mappingFunc: ProfileJsonMapper.profile,
    errorMappingFunc: (error) => ProfileFailure(ProfileFailureType.load, mapApiError(error)),
    httpErrorMappingFunc: (error) => ProfileFailure(
      error.code == 'profile.not_found' ? ProfileFailureType.notFound : ProfileFailureType.load,
      mapApiError(error),
    ),
  );

  @override
  Future<Either<ProfileFailure, String>> saveProfile({
    required String gender,
    required int weightKg,
    int? maxPushUps,
    int? benchPressKg,
    int? squatKg,
  }) => _api.put(
    services: ApiServices.profiles,
    method: '/me',
    data: SaveProfileRequest(
      gender: gender,
      weightKg: weightKg,
      maxPushUps: maxPushUps,
      benchPressKg: benchPressKg,
      squatKg: squatKg,
    ),
    mappingFunc: SavedProfileIdJsonMapper.map,
    errorMappingFunc: (error) => ProfileFailure(ProfileFailureType.save, mapApiError(error)),
    httpErrorMappingFunc: (error) => ProfileFailure(ProfileFailureType.save, mapApiError(error)),
  );
}
