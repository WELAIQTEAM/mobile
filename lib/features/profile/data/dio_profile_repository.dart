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
  Future<Either<ProfileFailure, UserProfile>> getProfile() => _api.get(
    services: ApiServices.profiles,
    method: '/me',
    mappingFunc: (data) {
      final profile = jsonObject(data);
      return UserProfile(
        id: requiredString(profile, 'id'),
        gender: requiredString(profile, 'gender'),
        weightKg: requiredInt(profile, 'weight_kg'),
        maxPushUps: requiredInt(profile, 'max_push_ups'),
        benchPressKg: requiredInt(profile, 'bench_press_kg'),
        squatKg: requiredInt(profile, 'squat_kg'),
      );
    },
    errorMappingFunc: (error) => ProfileFailure(ProfileFailureType.load, error),
    httpErrorMappingFunc: (error) => ProfileFailure(
      error.statusCode == 404 ? ProfileFailureType.notFound : ProfileFailureType.load,
      error,
    ),
  );

  @override
  Future<Either<ProfileFailure, Unit>> saveProfile({
    required String gender,
    required int weightKg,
    required int maxPushUps,
    required int benchPressKg,
    required int squatKg,
  }) => _api.put(
    services: ApiServices.profiles,
    method: '/me',
    data: {
      'gender': gender,
      'weight_kg': weightKg,
      'max_push_ups': maxPushUps,
      'bench_press_kg': benchPressKg,
      'squat_kg': squatKg,
    },
    mappingFunc: (_) => unit,
    errorMappingFunc: (error) => ProfileFailure(ProfileFailureType.save, error),
    httpErrorMappingFunc: (error) => ProfileFailure(ProfileFailureType.save, error),
  );
}
