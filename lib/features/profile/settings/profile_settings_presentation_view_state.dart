import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';

abstract interface class ProfileSettingsViewState {
  ProfileSettingsInitialParams get params;
  FutureResult<TrainingProgram> get program;
}

class ProfileSettingsPresentationViewState implements ProfileSettingsViewState {
  ProfileSettingsPresentationViewState.initial(this.params) : program = params.program;
  const ProfileSettingsPresentationViewState(this.params, this.program);
  @override
  final FutureResult<TrainingProgram> program;
  @override
  final ProfileSettingsInitialParams params;
}
