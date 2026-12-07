import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/statistics/ui_kit_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.name, this.subtitle, this.photo, this.onEdit});
  final VoidCallback? onEdit;
  final String name;
  final String? subtitle;
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final fallback = Icon(Icons.person_outline, color: t.colors.textSecondary, size: 40);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _HeaderGlow(t.colors.bgAccent.withValues(alpha: .10)),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.colors.bgSecondary,
                    border: Border.all(
                      color: t.colors.borderAccent,
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    ),
                    boxShadow: [t.accentGlow.copyWith(blurRadius: 20)],
                  ),
                  child: ClipOval(
                    child: photo == null
                        ? fallback
                        : Image(image: photo!, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
                  ),
                ),
                const SizedBox(height: 12),
                Text(name.toUpperCase(), textAlign: TextAlign.center, style: t.type.h2.main),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, textAlign: TextAlign.center, style: t.type.caption.secondary),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: Semantics(
            label: 'Edit profile',
            button: true,
            enabled: onEdit != null,
            child: UiKitGradientSurface(
              child: InkWell(
                onTap: onEdit,
                customBorder: const CircleBorder(),
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: Assets.profile.settings.edit.svg(
                      width: 18,
                      height: 18,
                      colorFilter: ColorFilter.mode(t.colors.textMain, BlendMode.srcIn),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderGlow extends CustomPainter {
  const _HeaderGlow(this.accent);
  final Color accent;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accent
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);
    canvas.drawOval(Rect.fromLTWH(size.width / 2 - 46.5, -16, 320, 180), paint);
  }

  @override
  bool shouldRepaint(_HeaderGlow old) => old.accent != accent;
}

class ProfileProgramCard extends StatelessWidget {
  const ProfileProgramCard({super.key, required this.programs, this.emptyTitle = '—', this.onProgram, this.onEmpty});
  final List<TrainingProgram> programs;
  final String emptyTitle;
  final ValueChanged<TrainingProgram>? onProgram;
  final VoidCallback? onEmpty;

  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(programs.length > 1 ? 'MY PROGRAMS · ${programs.length}' : 'MY PROGRAM', style: t.type.overline.secondary),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: t.colors.textOnAccent.withValues(alpha: .4),
                offset: const Offset(0, 14),
                blurRadius: 32,
              ),
            ],
          ),
          child: UiKitGradientSurface(
            radius: 20,
            blur: false,
            panel: true,
            child: Material(
              color: t.transparent,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  if (programs.isEmpty) _row(context, null),
                  for (final (index, program) in programs.indexed) ...[
                    if (index > 0) Divider(height: 1, thickness: 1, color: t.colors.borderMain),
                    _row(context, program),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, TrainingProgram? program) {
    final t = UiKitTheme.of(context);
    final active = program?.status == 'active';
    final scheduled = program?.status == 'scheduled';
    final multiple = programs.length > 1;
    final week = program?.currentWeek;
    final detail = program == null
        ? null
        : scheduled && multiple
        ? '${program.durationWeeks} ${program.durationWeeks == 1 ? 'week' : 'weeks'}'
        : week != null
        ? 'Week $week of ${program.durationWeeks}'
        : scheduled
        ? 'Scheduled'
        : null;
    return InkWell(
      onTap: program == null
          ? onEmpty
          : onProgram == null
          ? null
          : () => onProgram!(program),
      child: Padding(
        padding: EdgeInsets.only(
          left: 17,
          right: 17,
          top: program == programs.firstOrNull ? 17 : 16,
          bottom: program == programs.lastOrNull ? 21 : 20,
        ),
        child: Row(
          spacing: 12,
          children: [
            Assets.uikit.navigation.workout.svg(
              width: 26,
              height: 26,
              colorFilter: ColorFilter.mode(t.colors.textAccent, BlendMode.srcIn),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(program?.title ?? emptyTitle, style: t.type.body.main),
                  if (detail != null) Text(detail!, style: t.type.bodySmall.secondary),
                ],
              ),
            ),
            if (active || scheduled && multiple)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: active ? t.colors.bgAccentSubtle : t.colors.bgControl,
                  border: Border.all(color: active ? t.colors.borderAccent : t.colors.borderMain),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, right: 12, top: 6, bottom: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active ? t.colors.bgAccent : t.colors.textSecondary,
                        ),
                        child: const SizedBox.square(dimension: 8),
                      ),
                      Text(
                        active ? 'ACTIVE' : 'NOT STARTED',
                        style: active ? t.type.overline.accent : t.type.overline.main,
                      ),
                    ],
                  ),
                ),
              ),
            const _Chevron(),
          ],
        ),
      ),
    );
  }
}

class ProfileSetting {
  const ProfileSetting({required this.icon, required this.title, this.value, this.onTap});
  final SvgGenImage icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
}

class ProfileSettingsGroup extends StatelessWidget {
  const ProfileSettingsGroup({super.key, required this.title, required this.items});
  final String title;
  final List<ProfileSetting> items;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(title.toUpperCase(), style: t.type.overline.secondary),
        const SizedBox(height: 8),
        UiKitPanel(
          child: Padding(
            padding: const EdgeInsets.all(1),
            child: Column(
              children: [
                for (final (i, item) in items.indexed) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: t.colors.borderMain),
                  InkWell(
                    onTap: item.onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        spacing: 12,
                        children: [
                          item.icon.svg(
                            width: 20,
                            height: 20,
                            colorFilter: ColorFilter.mode(t.colors.textAccent, BlendMode.srcIn),
                          ),
                          Expanded(child: Text(item.title, style: t.type.body.main)),
                          if (item.value != null) Text(item.value!, style: t.type.bodySmall.secondary),
                          const _Chevron(),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();
  @override
  Widget build(BuildContext context) => Assets.uikit.iconWorkoutChevron.svg(
    width: 20,
    height: 20,
    colorFilter: ColorFilter.mode(UiKitTheme.of(context).colors.textSecondary, BlendMode.srcIn),
  );
}

@Preview(name: 'Profile header')
Widget profileHeaderPreview() => const ProfileHeader(name: 'Mark Peterson', subtitle: 'Member since Oct 2026 · London');
@Preview(name: 'Program')
Widget profileProgramPreview() => ProfileProgramCard(
  programs: [
    TrainingProgram(
      id: 'strength',
      title: 'Full body strength',
      status: 'active',
      startDate: DateTime(2026),
      durationWeeks: 12,
      currentWeek: 3,
      phases: const [],
      counts: (total: 36, finished: 6, skipped: 0),
    ),
  ],
);
@Preview(name: 'Settings')
Widget profileSettingsPreview() => ProfileSettingsGroup(
  title: 'Connections',
  items: [ProfileSetting(icon: Assets.profile.settings.agents, title: 'AI agents', value: '1 connected')],
);
