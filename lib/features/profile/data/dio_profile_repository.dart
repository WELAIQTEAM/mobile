import 'package:dartz/dartz.dart';

import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/features/profile/data/mappers/profile_json_mapper.dart';
import 'package:fitai/features/profile/data/mappers/saved_profile_id_json_mapper.dart';
import 'package:fitai/features/profile/data/models/profile_requests.dart';
import 'package:fitai/features/profile/domain/model/failures/get_profile_failure.dart';
import 'package:fitai/features/profile/domain/model/failures/save_profile_failure.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

class DioProfileRepository implements ProfileRepository {
  const DioProfileRepository(this._api);

  final DioService _api;

  @override
  Future<Either<GetProfileFailure, UserProfile>> getProfile() => _api.get(
    services: ApiServices.profiles,
    method: '/me',
    mappingFunc: ProfileJsonMapper.profile,
    errorMappingFunc: (error) => GetProfileFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => error.code == 'profile.not_found'
        ? GetProfileFailure.notFound(mapApiError(error))
        : GetProfileFailure.unknown(mapApiError(error)),
  );

  @override
  Future<Either<SaveProfileFailure, String>> saveProfile({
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
    errorMappingFunc: (error) => SaveProfileFailure.unknown(mapApiError(error)),
    httpErrorMappingFunc: (error) => SaveProfileFailure.unknown(mapApiError(error)),
  );
}
