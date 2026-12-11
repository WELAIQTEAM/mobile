import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/use_cases/resolve_auth_destination_use_case.dart';
import 'package:fitai/features/splash/domain/model/launch_destination.dart';
import 'package:fitai/features/splash/domain/model/resolve_launch_failure.dart';

class ResolveLaunchDestinationUseCase {
  const ResolveLaunchDestinationUseCase(this._auth);

  final ResolveAuthDestinationUseCase _auth;

  Future<Either<ResolveLaunchFailure, LaunchDestination>> execute() async {
    final authResult = await _auth.execute();
    return authResult.fold<Either<ResolveLaunchFailure, LaunchDestination>>(
      (authFailure) => failure<ResolveLaunchFailure, LaunchDestination>(
        ResolveLaunchFailure(
          ResolveLaunchFailureType.authentication,
          authFailure,
        ),
      ),
      (destination) {
        if (destination == null) {
          return success(const LaunchDestination(LaunchDestinationType.firstOpen));
        }
        return success<ResolveLaunchFailure, LaunchDestination>(
          LaunchDestination(
            destination.hasActiveProgramWithWorkouts ? LaunchDestinationType.home : LaunchDestinationType.onboarding,
            subject: destination.subject,
          ),
        );
      },
    );
  }
}
