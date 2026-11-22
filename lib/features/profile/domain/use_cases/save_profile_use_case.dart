import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/profile/domain/model/failures/save_profile_failure.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

class SaveProfileUseCase {
  const SaveProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<SaveProfileFailure, String>> execute({
    required String gender,
    required int weightKg,
    int? maxPushUps,
    int? benchPressKg,
    int? squatKg,
  }) => _repository
      .saveProfile(
        gender: gender,
        weightKg: weightKg,
        maxPushUps: maxPushUps,
        benchPressKg: benchPressKg,
        squatKg: squatKg,
      )
      .mapFailure((failure) => SaveProfileFailure.unknown(failure.cause));
}
