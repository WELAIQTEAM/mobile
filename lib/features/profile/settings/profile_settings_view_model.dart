import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/home/data/programs_api.dart';
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/profile/settings/profile_settings_navigator.dart';
import 'package:fitai/features/profile/settings/profile_settings_presentation_view_state.dart';

class ProfileSettingsViewModel extends AppCubit<ProfileSettingsViewState> {
  ProfileSettingsViewModel(super.initialState, this._navigator, this._programsApi);
  final ProgramsApi _programsApi;

  @override
  void onInit() {
    if (state.params.section == ProfileSection.program && !state.program.isFulfilled) loadProgram();
  }

  Future<void> loadProgram() async {
    final params = state.params;
    emit(ProfileSettingsPresentationViewState(params, const FutureResult.pending()));
    await _programsApi.list().doOn(
      success: (items) {
        if (!isClosed) emit(ProfileSettingsPresentationViewState(params, FutureResult.success(items.currentProgram)));
      },
      fail: (failure) {
        if (!isClosed)
          emit(
            ProfileSettingsPresentationViewState(
              params,
              failure.type == ApiErrorType.cancelled ? const FutureResult.empty() : const FutureResult.rejected(null),
            ),
          );
      },
    );
  }

  final ProfileSettingsNavigator _navigator;
  void back() => _navigator.back();
  Future<void> confirmDelete() => _navigator.showDeleteConfirmation();
}
