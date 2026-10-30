import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';

import 'package:fitai/features/auth/domain/model/failures/get_current_subject_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentSubjectUseCase {
  const GetCurrentSubjectUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<GetCurrentSubjectFailure, String?>> execute() =>
      _repository.currentSubject().mapFailure(GetCurrentSubjectFailure.unknown);
}
