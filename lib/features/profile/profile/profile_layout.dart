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
    this.loading = false,
    this.coach = 'Connection unavailable',
    this.coachUpdate,
    this.program = 'Program unavailable',
    this.programDetail,
    this.week = 0,
    this.weeks = 0,
    this.agents,
    this.health,
    this.reminders,
    this.membership,
  });
  final String name, coach, program;
  final String? subtitle, coachUpdate, programDetail, agents, health, reminders, membership;
  final int week, weeks;
  final ImageProvider? photo;
  final ProfileLifetimeStats? stats;
  final bool signingOut, hasError, loading;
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
            const SizedBox(height: 20),
            UiKitMetricStrip(
              items: [
                (s?.workouts.toString() ?? '—', 'Workouts'),
                (s == null ? '—' : '${s.streak} WK', 'Streak'),
                (s?.records.toString() ?? '—', 'PRs'),
                (s == null ? '—' : '${s.hours}H', 'Trained'),
              ],
            ),
            if (loading && s == null)
              LinearProgressIndicator(color: t.colors.bgAccent, backgroundColor: t.colors.bgControl),
            if (hasError)
              TextButton(
                onPressed: onRefresh,
                child: Text('Could not load profile · Retry', style: t.type.caption.accent),
              ),
            const SizedBox(height: 20),
            ProfileCoachCard(onTap: () => onOpen?.call(ProfileSection.agents), title: coach, detail: coachUpdate),
            const SizedBox(height: 20),
            ProfileProgramCard(
              onTap: () => onOpen?.call(ProfileSection.program),
              title: program,
              detail: programDetail,
              week: week,
              weeks: weeks,
            ),
            const SizedBox(height: 20),
            ProfileSettingsGroup(
              title: 'Connections',
              items: [
                ProfileSetting(
                  icon: icons.agents,
                  onTap: () => onOpen?.call(ProfileSection.agents),
                  title: 'AI agents',
                  value: agents,
                ),
                ProfileSetting(icon: icons.health, title: 'Apple Health', value: health),
              ],
            ),
            const SizedBox(height: 20),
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
                  value: 'kg · cm',
                ),
                ProfileSetting(icon: icons.language, title: 'Language', value: 'English'),
              ],
            ),
            const SizedBox(height: 20),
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
            const SizedBox(height: 20),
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
