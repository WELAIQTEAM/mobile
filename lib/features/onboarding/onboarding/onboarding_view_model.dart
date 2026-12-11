import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/domain/use_cases/finish_onboarding_use_case.dart';
import 'package:fitai/features/onboarding/domain/use_cases/load_onboarding_answers_use_case.dart';
import 'package:fitai/features/onboarding/domain/use_cases/select_onboarding_gender_use_case.dart';
import 'package:fitai/features/onboarding/domain/use_cases/update_onboarding_strength_use_case.dart';
import 'package:fitai/features/onboarding/domain/use_cases/update_onboarding_weight_use_case.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_initial_params.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_navigator.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_presentation_view_state.dart';
import 'package:fitai/features/onboarding/presentation/onboarding_failure_displayable_error.dart';

class OnboardingViewModel extends AppCubit<OnboardingViewState> {
  OnboardingViewModel(
    super.initialState,
    this._navigator,
    this._loadAnswersUseCase,
    this._selectGenderUseCase,
    this._updateWeightUseCase,
    this._updateStrengthUseCase,
    this._finishUseCase,
    this._params,
  );

  final OnboardingNavigator _navigator;
  final LoadOnboardingAnswersUseCase _loadAnswersUseCase;
  final SelectOnboardingGenderUseCase _selectGenderUseCase;
  final UpdateOnboardingWeightUseCase _updateWeightUseCase;
  final UpdateOnboardingStrengthUseCase _updateStrengthUseCase;
  final FinishOnboardingUseCase _finishUseCase;
  final OnboardingInitialParams _params;

  OnboardingPresentationViewState get _current => state as OnboardingPresentationViewState;

  @override
  void onInit() {
    _loadAnswersUseCase
        .execute(subject: _params.subject)
        .doOn(
          success: (answers) => emit(_current.copyWith(answers: answers)),
          fail: (failure) {
            Future<void>.microtask(() {
              safeCall(_navigator)?.showError(failure.displayableError());
            });
          },
        );
  }

  void selectGender(String gender) => emit(
    _current.copyWith(
      answers: _selectGenderUseCase.execute(_current.answers, gender),
    ),
  );

  void setWeight(String value) => emit(
    _current.copyWith(
      answers: _updateWeightUseCase.execute(_current.answers, value),
    ),
  );

  void setStrength(String field, String value) => emit(
    _current.copyWith(
      answers: _updateStrengthUseCase.execute(_current.answers, field, value),
    ),
  );

  void setUnknown(String field) => emit(
    _current.copyWith(
      answers: _updateStrengthUseCase.execute(_current.answers, field, null),
    ),
  );

  void onNext() {
    if (_current.step == 0) emit(_current.copyWith(step: 1));
  }

  void onBack() {
    if (_current.step == 1) emit(_current.copyWith(step: 0));
  }

  Future<void> onFinish() async {
    if (_current.isSaving) return;
    await _finishUseCase
        .execute(_current.answers, subject: _params.subject)
        .doOn(
          success: (_) => safeCall(_navigator)?.openHome(),
          fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
        )
        .observeStatusChanges((result) => safeEmit(_current.copyWith(saveResult: result)));
  }
}
