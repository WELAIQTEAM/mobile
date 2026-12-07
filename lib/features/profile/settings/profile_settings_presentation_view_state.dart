import 'package:fitai/features/profile/domain/model/profile_units.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';

abstract interface class ProfileSettingsViewState {
  ProfileUnits get units;
  bool get savingUnits;
  ProfileSettingsInitialParams get params;
  FutureResult<TrainingProgram> get program;
}

class ProfileSettingsPresentationViewState implements ProfileSettingsViewState {
  ProfileSettingsPresentationViewState.initial(this.params, {this.units = const ProfileUnits()})
    : savingUnits = false,
      program = params.program;
  const ProfileSettingsPresentationViewState(
    this.params,
    this.program, {
    this.units = const ProfileUnits(),
    this.savingUnits = false,
  });
  @override
  final ProfileUnits units;
  @override
  final bool savingUnits;
  @override
  final FutureResult<TrainingProgram> program;
  @override
  final ProfileSettingsInitialParams params;
}
