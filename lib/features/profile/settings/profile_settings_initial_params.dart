import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';

enum ProfileSection {
  edit('edit', 'Edit profile'),
  program('program', 'My program'),
  reminders('reminders', 'Reminders'),
  membership('membership', 'Membership'),
  privacy('privacy', 'Privacy & data'),
  units('units', 'Units'),
  agents('agents', 'AI agents');

  const ProfileSection(this.slug, this.title);
  final String slug, title;
}

class ProfileSettingsInitialParams {
  const ProfileSettingsInitialParams(
    this.section, {
    this.name,
    this.photo,
    this.profile,
    this.program = const FutureResult.empty(),
  });
  final ProfileSection section;
  final String? name, photo;
  final UserProfile? profile;
  final FutureResult<TrainingProgram> program;
  factory ProfileSettingsInitialParams.fromRouteExtra(Object? extra, ProfileSection section) =>
      extra is ProfileSettingsInitialParams && extra.section == section ? extra : ProfileSettingsInitialParams(section);
}
