import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';

import 'package:fitai/features/auth/domain/model/failures/get_access_token_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';

class GetAccessTokenUseCase {
  const GetAccessTokenUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<GetAccessTokenFailure, String?>> execute() =>
      _repository.getAccessToken().mapFailure(GetAccessTokenFailure.unknown);
}
