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
            painter: _HeaderGlow(t.colors.bgAccentSubtle, t.colors.textSecondary.withValues(alpha: .06)),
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
                    boxShadow: [t.accentGlow],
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
  const _HeaderGlow(this.accent, this.cool);
  final Color accent, cool;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36);
    canvas.drawOval(Rect.fromLTWH(center - 156.5, 4, 170, 90), paint..color = cool);
    canvas.drawOval(Rect.fromLTWH(center - 36.5, 54, 200, 90), paint..color = accent);
  }

  @override
  bool shouldRepaint(_HeaderGlow old) => old.accent != accent || old.cool != cool;
}

class ProfileCoachCard extends StatelessWidget {
  const ProfileCoachCard({super.key, required this.title, this.onTap, this.detail});
  final VoidCallback? onTap;
  final String title;
  final String? detail;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return UiKitPanel(
      highlighted: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            spacing: 12,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: t.colors.bgAccent,
                child: Assets.profile.settings.coach.svg(
                  width: 22,
                  height: 22,
                  colorFilter: ColorFilter.mode(t.colors.textOnAccent, BlendMode.srcIn),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text('YOUR AI COACH', style: t.type.overline.accent),
                    Text(title, style: t.type.body.main),
                    if (detail != null) Text(detail!, style: t.type.caption.secondary),
                  ],
                ),
              ),
              const _Chevron(),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileProgramCard extends StatelessWidget {
  const ProfileProgramCard({super.key, required this.title, this.onTap, this.detail, this.weeks = 0, this.week = 0});
  final VoidCallback? onTap;
  final String title;
  final String? detail;
  final int weeks, week;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return UiKitPanel(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text('MY PROGRAM', style: t.type.overline.accent),
                        Text(title.toUpperCase(), style: t.type.h3.main),
                        if (detail != null) Text(detail!, style: t.type.caption.secondary),
                      ],
                    ),
                  ),
                  const _Chevron(),
                ],
              ),
              if (weeks > 0) ...[
                const SizedBox(height: 12),
                Row(
                  spacing: 4,
                  children: [
                    for (var i = 0; i < weeks; i++)
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: i < week ? t.colors.bgAccent : t.colors.bgControlStrong,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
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
@Preview(name: 'AI coach')
Widget profileCoachPreview() =>
    const ProfileCoachCard(title: 'Connected to ChatGPT', detail: 'Last update · 2 days ago');
@Preview(name: 'Program')
Widget profileProgramPreview() => const ProfileProgramCard(
  title: 'Full body strength',
  detail: 'Week 1 of 12 · 3× per week · Gym',
  weeks: 12,
  week: 1,
);
@Preview(name: 'Settings')
Widget profileSettingsPreview() => ProfileSettingsGroup(
  title: 'Connections',
  items: [ProfileSetting(icon: Assets.profile.settings.agents, title: 'AI agents', value: '1 connected')],
);
