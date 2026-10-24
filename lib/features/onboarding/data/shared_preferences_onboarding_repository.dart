import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitai/core/data/repository_result.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_failure.dart';
import 'package:fitai/features/onboarding/domain/repositories/onboarding_repository.dart';

class SharedPreferencesOnboardingRepository implements OnboardingRepository {
  const SharedPreferencesOnboardingRepository(this._preferences);

  final SharedPreferences _preferences;
  String _prefixFor(String? subject) => subject == null || subject.isEmpty
      ? 'onboarding.'
      : 'onboarding.${Uri.encodeComponent(subject)}.';

  @override
  Either<OnboardingFailure, bool> isCompleteFor({String? subject}) =>
      captureRepositorySync<OnboardingFailure, bool>(
        () => _preferences.getBool('${_prefixFor(subject)}complete') ?? false,
        (error) =>
            OnboardingFailure(OnboardingFailureType.readCompletion, error),
      );

  @override
  Either<OnboardingFailure, OnboardingAnswers> read({
    String? subject,
  }) => captureRepositorySync<OnboardingFailure, OnboardingAnswers>(
    () => OnboardingAnswers(
      gender: _preferences.getString('${_prefixFor(subject)}gender') ?? 'male',
      weightKg: _preferences.getInt('${_prefixFor(subject)}weight_kg') ?? 78,
      pushUps: _preferences.getInt('${_prefixFor(subject)}push_ups'),
      benchPressKg: _preferences.getInt('${_prefixFor(subject)}bench_press_kg'),
      squatKg: _preferences.getInt('${_prefixFor(subject)}squat_kg'),
    ),
    (error) => OnboardingFailure(OnboardingFailureType.readAnswers, error),
  );

  @override
  Future<Either<OnboardingFailure, Unit>> save(
    OnboardingAnswers answers, {
    String? subject,
  }) => captureRepository<OnboardingFailure, Unit>(() async {
    final prefix = _prefixFor(subject);
    _ensureSaved(
      await _preferences.setString('${prefix}gender', answers.gender),
    );
    _ensureSaved(
      await _preferences.setInt('${prefix}weight_kg', answers.weightKg),
    );
    await _setOptionalInt(prefix, 'push_ups', answers.pushUps);
    await _setOptionalInt(prefix, 'bench_press_kg', answers.benchPressKg);
    await _setOptionalInt(prefix, 'squat_kg', answers.squatKg);
    _ensureSaved(await _preferences.setBool('${prefix}complete', true));
    return unit;
  }, (error) => OnboardingFailure(OnboardingFailureType.saveAnswers, error));

  Future<void> _setOptionalInt(String prefix, String key, int? value) async {
    if (value == null) {
      _ensureSaved(await _preferences.remove('$prefix$key'));
    } else {
      _ensureSaved(await _preferences.setInt('$prefix$key', value));
    }
  }

  void _ensureSaved(bool saved) {
    if (!saved) throw StateError('Could not save onboarding answers.');
  }
}
