import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';
import 'package:fitai/features/profile/domain/model/failures/get_profile_failure.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

class GetProfileUseCase {
  const GetProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<GetProfileFailure, UserProfile>> execute() =>
      _repository.getProfile().mapFailure((failure) => GetProfileFailure.unknown(failure.cause));
}
