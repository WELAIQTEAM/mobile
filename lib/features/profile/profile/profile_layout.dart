import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/features/profile/profile/profile_components.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/statistics/ui_kit_metric_strip.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ProfileLayout extends StatelessWidget {
  const ProfileLayout({
    super.key,
    required this.name,
    this.photo,
    this.subtitle,
    this.stats,
    required this.onRefresh,
    required this.onSignOut,
    this.onOpen,
    this.signingOut = false,
    this.hasError = false,
    required this.programs,
    this.emptyProgramTitle = '—',
    this.onProgram,
    this.unitSummary = 'kg · cm',
    this.health,
    this.reminders,
    this.membership,
  });
  final String name, emptyProgramTitle, unitSummary;
  final List<TrainingProgram> programs;
  final ValueChanged<TrainingProgram>? onProgram;
  final String? subtitle, health, reminders, membership;
  final ImageProvider? photo;
  final ProfileLifetimeStats? stats;
  final bool signingOut, hasError;
  final Future<void> Function() onRefresh;
  final VoidCallback onSignOut;
  final ValueChanged<ProfileSection>? onOpen;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), icons = Assets.profile.settings, s = stats;
    return UiKitScaffold(
      bodyBuilder: (context, insets) => RefreshIndicator.noSpinner(
        onRefresh: onRefresh,
        child: ListView(
          padding: EdgeInsets.only(
            left: insets.left + 16,
            right: insets.right + 16,
            top: insets.top + 12,
            bottom: insets.bottom + 24,
          ),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ProfileHeader(
              onEdit: () => onOpen?.call(ProfileSection.edit),
              name: name,
              subtitle: subtitle,
              photo: photo,
            ),
            const SizedBox(height: 24),
            UiKitMetricStrip(
              items: [
                (s?.workouts.toString() ?? '—', 'Workouts'),
                (s == null ? '—' : '${s.streak} WK', 'Streak'),
                (s?.records.toString() ?? '—', 'PRs'),
                (s == null ? '—' : '${s.hours}H', 'Trained'),
              ],
            ),
            if (hasError)
              TextButton(
                onPressed: onRefresh,
                child: Text('Could not load profile · Retry', style: t.type.caption.accent),
              ),
            const SizedBox(height: 24),
            ProfileProgramCard(
              programs: programs,
              emptyTitle: emptyProgramTitle,
              onProgram: onProgram,
              onEmpty: () => onOpen?.call(ProfileSection.program),
            ),
            const SizedBox(height: 24),
            ProfileSettingsGroup(
              title: 'Connections',
              items: [
                ProfileSetting(icon: icons.health, title: 'Apple Health', value: health),
              ],
            ),
            const SizedBox(height: 24),
            ProfileSettingsGroup(
              title: 'Preferences',
              items: [
                ProfileSetting(
                  icon: icons.reminders,
                  onTap: () => onOpen?.call(ProfileSection.reminders),
                  title: 'Reminders',
                  value: reminders,
                ),
                ProfileSetting(
                  icon: icons.units,
                  onTap: () => onOpen?.call(ProfileSection.units),
                  title: 'Units',
                  value: unitSummary,
                ),
                ProfileSetting(icon: icons.language, title: 'Language', value: 'English'),
              ],
            ),
            const SizedBox(height: 24),
            ProfileSettingsGroup(
              title: 'Account',
              items: [
                ProfileSetting(
                  icon: icons.membership,
                  onTap: () => onOpen?.call(ProfileSection.membership),
                  title: 'Membership',
                  value: membership,
                ),
                ProfileSetting(icon: icons.help, title: 'Help & feedback', value: null),
                ProfileSetting(
                  icon: icons.privacy,
                  onTap: () => onOpen?.call(ProfileSection.privacy),
                  title: 'Privacy & data',
                  value: null,
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 44,
              child: TextButton(
                onPressed: signingOut ? null : onSignOut,
                child: Text(signingOut ? 'Logging out…' : 'Log out', style: t.type.body.secondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
