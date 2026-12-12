import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/model/auth_destination.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/home/domain/model/failures/check_active_program_failure.dart';

class ResolveAuthDestinationUseCase {
  const ResolveAuthDestinationUseCase(this._auth, this._hasActiveProgramWithWorkouts, [this._selectSession]);

  final void Function(String?)? _selectSession;

  final AuthRepository _auth;
  final Future<Either<CheckActiveProgramFailure, bool>> Function() _hasActiveProgramWithWorkouts;

  Future<Either<AuthFailure, AuthDestination?>> execute() =>
      _auth.currentSubject().mapFailure((_) => const AuthFailure(AuthFailureType.session)).flatMap((subject) {
        _selectSession?.call(subject);
        if (subject == null) {
          return Future.value(success<AuthFailure, AuthDestination?>(null));
        }
        return _hasActiveProgramWithWorkouts()
            .mapFailure((error) => AuthFailure(AuthFailureType.programs, error.error))
            .map<AuthDestination?>(
              (hasActiveProgramWithWorkouts) => success(
                AuthDestination(subject: subject, hasActiveProgramWithWorkouts: hasActiveProgramWithWorkouts),
              ),
            );
      });
}
