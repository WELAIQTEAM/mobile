import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/first_open/domain/use_cases/complete_first_open_use_case.dart';
import 'package:fitai/features/onboarding/first_open/first_open_navigator.dart';
import 'package:fitai/features/onboarding/first_open/first_open_presentation_view_state.dart';
import 'package:fitai/features/onboarding/presentation/onboarding_failure_displayable_error.dart';

class FirstOpenViewModel extends AppCubit<FirstOpenViewState> {
  FirstOpenViewModel(
    super.initialState,
    this._navigator,
    this._completeFirstOpen,
  );

  static const stepCount = 3;

  final FirstOpenNavigator _navigator;
  final CompleteFirstOpenUseCase _completeFirstOpen;

  FirstOpenPresentationViewState get _current =>
      state as FirstOpenPresentationViewState;

  Future<void> onStepChanged(int step) async {
    if (step < 0 || step >= stepCount) return;
    emit(_current.copyWith(step: step));
    if (step == stepCount - 1) {
      await _completeFirstOpen
          .execute()
          .doOn(
            fail: (failure) {
              if (!isClosed) _navigator.showError(failure.displayableError());
            },
          )
          .observeStatusChanges((result) {
            if (!isClosed) emit(_current.copyWith(reachResult: result));
          });
    }
  }

  Future<void> onStartUsing() async {
    if (_current.isOpeningAuth) return;
    await _completeFirstOpen
        .execute()
        .doOn(
          success: (_) {
            if (!isClosed) _navigator.openAuth();
          },
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(completionResult: result));
        });
  }
}
