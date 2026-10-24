import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitai/core/data/repository_result.dart';
import 'package:fitai/features/onboarding/first_open/domain/model/first_open_failure.dart';
import 'package:fitai/features/onboarding/first_open/domain/repositories/first_open_repository.dart';

class SharedPreferencesFirstOpenRepository implements FirstOpenRepository {
  const SharedPreferencesFirstOpenRepository(this._preferences);

  static const _lastStepReachedKey = 'first_open.last_step_reached';

  final SharedPreferences _preferences;

  @override
  Either<FirstOpenFailure, bool> get hasReachedLastStep =>
      captureRepositorySync<FirstOpenFailure, bool>(
        () => _preferences.getBool(_lastStepReachedKey) ?? false,
        (error) => FirstOpenFailure(FirstOpenFailureType.readProgress, error),
      );

  @override
  Future<Either<FirstOpenFailure, Unit>> markLastStepReached() =>
      captureRepository<FirstOpenFailure, Unit>(() async {
        if (!await _preferences.setBool(_lastStepReachedKey, true)) {
          throw StateError('Could not save first-open progress.');
        }
        return unit;
      }, (error) => FirstOpenFailure(FirstOpenFailureType.saveProgress, error));
}
