import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/statistics/ui_kit_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ProfileSettingsLayout extends StatelessWidget {
  const ProfileSettingsLayout({
    super.key,
    required this.section,
    required this.onBack,
    required this.onDelete,
    this.name,
    this.photo,
    this.email,
    this.birthday,
    this.sex,
    this.height,
    this.weight,
    this.planTitle,
    this.programWeek,
    this.subscription,
    this.connectedAgent,
    this.agentUpdate,
  });
  final ProfileSection section;
  final VoidCallback onBack, onDelete;
  final ImageProvider? photo;
  final String? name, email, birthday, sex, height, weight, planTitle, subscription, connectedAgent, agentUpdate;
  final int? programWeek;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final edit = section == ProfileSection.edit;
    final eyebrow = switch (section) {
      ProfileSection.membership => 'ACCOUNT',
      ProfileSection.program => '12 WEEKS · 3× PER WEEK',
      _ => null,
    };
    return UiKitScaffold(
      appBar: UiKitAppBar(
        toolbarHeight: 68,
        leadingWidth: 76,
        onBack: onBack,
        backgroundColor: t.colors.bgMain,
        backButton: UiKitGradientSurface(
          child: SizedBox.square(
            dimension: 44,
            child: IconButton(
              tooltip: 'Back',
              onPressed: onBack,
              icon: Assets.uikit.chevronRight.svg(
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(t.colors.textMain, BlendMode.srcIn),
              ),
            ),
          ),
        ),
      ),
      bodyBuilder: (context, insets) => Stack(
        children: [
          ListView(
            padding: EdgeInsets.only(
              left: 16 + insets.left,
              right: 16 + insets.right,
              top: insets.top,
              bottom: insets.bottom + (edit ? 92 : 24),
            ),
            children: [
              if (eyebrow != null) ...[Text(eyebrow, style: t.type.overline.accent), const SizedBox(height: 2)],
              Text(
                (section == ProfileSection.program ? (planTitle ?? section.title) : section.title).toUpperCase(),
                style: t.type.h1.main,
              ),
              ...switch (section) {
                ProfileSection.edit => _edit(context),
                ProfileSection.program => _program(context),
                ProfileSection.reminders => _reminders(context),
                ProfileSection.membership => _membership(context),
                ProfileSection.privacy => _privacy(context),
                ProfileSection.units => _units(context),
                ProfileSection.agents => _agents(context),
              },
            ],
          ),
          if (edit)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: t.bottomActionFade),
                child: Padding(
                  padding: EdgeInsets.only(
                    left: 16 + insets.left,
                    right: 16 + insets.right,
                    bottom: insets.bottom + 10,
                    top: 24,
                  ),
                  child: const UiKitButton(label: 'Save', onPressed: null, retainAppearanceWhenDisabled: true),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _edit(BuildContext context) {
    final t = UiKitTheme.of(context);
    return [
      const SizedBox(height: 20),
      Center(
        child: CircleAvatar(
          radius: 44,
          backgroundColor: t.colors.bgSecondary,
          foregroundImage: photo,
          onForegroundImageError: photo == null ? null : (_, _) {},
          child: Icon(Icons.person_outline, color: t.colors.textSecondary),
        ),
      ),
      const SizedBox(height: 8),
      Text('Change photo', textAlign: TextAlign.center, style: t.type.body.accent),
      const _Label('About you'),
      _Group([
        _Entry('Name', value: name ?? '—'),
        _Entry('Email', value: email ?? '—'),
        _Entry('Date of birth', value: birthday ?? '—'),
        _Entry('Sex', value: sex ?? '—'),
      ]),
      const _Label('Body'),
      _Group([_Entry('Height', value: height ?? '—'), _Entry('Weight', value: weight ?? '—')]),
    ];
  }

  List<Widget> _program(BuildContext context) => [
    const SizedBox(height: 16),
    _ProgramStages(week: programWeek),
    const SizedBox(height: 16),
    const _Group([
      _Entry('Change program', detail: 'Pick a new plan — history stays', icon: Icons.autorenew),
      _Entry('Restart program', detail: 'Start again from week 1', icon: Icons.restart_alt),
    ]),
  ];
  List<Widget> _reminders(BuildContext context) => const [
    SizedBox(height: 20),
    _Group([
      _Entry('Workout reminder', detail: 'Mon Wed Fri · 18:00', trailing: _SettingSwitch(true)),
      _Entry('Rest timer sound', detail: 'Beep when rest ends', trailing: _SettingSwitch(true)),
      _Entry('Weekly summary', detail: 'Sunday evening', trailing: _SettingSwitch(true)),
      _Entry('New PR celebration', detail: 'Push when you beat a record', trailing: _SettingSwitch(false)),
    ]),
    _Label('Reminder time'),
    _Group([_Entry('Time', value: '18:00'), _Entry('Days', value: 'Mon Wed Fri')]),
  ];
  List<Widget> _membership(BuildContext context) {
    final t = UiKitTheme.of(context);
    return [
      const SizedBox(height: 24),
      UiKitPanel(
        highlighted: true,
        child: Padding(
          padding: const EdgeInsets.all(21),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Assets.profile.settings.membership.svg(
                width: 28,
                height: 28,
                colorFilter: ColorFilter.mode(t.colors.textAccent, BlendMode.srcIn),
              ),
              Text('WELAIQ PRO', style: t.type.h2.main),
              Text(subscription ?? '—', style: t.type.bodySmall.secondary),
            ],
          ),
        ),
      ),
      const _Label('Included', gap: 24),
      _Group([
        for (final title in [
          'Personal 12-week programs',
          'Video for every exercise',
          'Full progress & history',
          'Adaptive weights',
        ])
          _Entry(title, trailing: Icon(Icons.check, size: 22, color: t.colors.textAccent)),
      ]),
      const SizedBox(height: 16),
      const _Group([_Entry('Manage subscription', detail: 'Opens App Store'), _Entry('Restore purchases')]),
    ];
  }

  List<Widget> _privacy(BuildContext context) => [
    const SizedBox(height: 16),
    const _Group([
      _Entry('Privacy policy'),
      _Entry('Terms of use'),
      _Entry('Analytics', detail: 'Help us improve the app', trailing: _SettingSwitch(true)),
    ]),
    const SizedBox(height: 16),
    const _Group([_Entry('Export my data', detail: 'Workouts and history as a file')]),
    const SizedBox(height: 16),
    _Group([
      _Entry(
        'Delete account',
        detail: 'Removes all workouts and progress',
        icon: Icons.delete_outline,
        destructive: true,
        onTap: onDelete,
        trailing: const SizedBox.shrink(),
      ),
    ]),
  ];
  List<Widget> _units(BuildContext context) => const [
    SizedBox(height: 16),
    _Group([
      _Entry('Weight', vertical: 8, trailing: _UnitPair('kg', 'lb')),
      _Entry('Height', vertical: 8, trailing: _UnitPair('cm', 'ft')),
      _Entry('Distance', vertical: 8, trailing: _UnitPair('km', 'mi')),
    ]),
  ];
  List<Widget> _agents(BuildContext context) {
    final t = UiKitTheme.of(context);
    return [
      const SizedBox(height: 4),
      Text(
        'Your coach lives in your AI app. It asks about your goals, body and equipment, then builds and adjusts your program here.',
        style: t.type.bodySmall.secondary,
      ),
      if (connectedAgent != null) ...[
        const _Label('Connected'),
        _Group([_Agent(connectedAgent!, agentUpdate ?? '', connected: true)]),
      ],
      const _Label('Available'),
      _Group([
        const _Agent('Claude', 'Connect to use as your coach'),
        const _Agent('Gemini', 'Connect to use as your coach'),
        const _Agent('Another AI agent', 'Any assistant that supports MCP', other: true),
      ]),
    ];
  }
}

class _Label extends StatelessWidget {
  const _Label(this.label, {this.gap = 20});
  final String label;
  final double gap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: gap, bottom: 8),
    child: Text(label.toUpperCase(), style: UiKitTheme.of(context).type.overline.secondary),
  );
}

class _Group extends StatelessWidget {
  const _Group(this.rows);
  final List<Widget> rows;
  @override
  Widget build(BuildContext context) => UiKitPanel(
    child: Padding(
      padding: const EdgeInsets.all(1),
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) Divider(height: 1, thickness: 1, color: UiKitTheme.of(context).colors.borderMain),
            row,
          ],
        ],
      ),
    ),
  );
}

class _Entry extends StatelessWidget {
  const _Entry(
    this.title, {
    this.detail,
    this.value,
    this.icon,
    this.trailing,
    this.destructive = false,
    this.onTap,
    this.vertical = 12,
  });
  final String title;
  final String? detail, value;
  final IconData? icon;
  final Widget? trailing;
  final bool destructive;
  final VoidCallback? onTap;
  final double vertical;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: vertical),
        child: Row(
          spacing: 12,
          children: [
            if (icon != null) Icon(icon, size: 20, color: destructive ? t.colors.textError : t.colors.textAccent),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(title, style: destructive ? t.type.body.error : t.type.body.main),
                  if (detail != null) Text(detail!, style: t.type.caption.secondary),
                ],
              ),
            ),
            if (value != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .45),
                child: Text(value!, textAlign: TextAlign.end, style: t.type.bodySmall.secondary),
              ),
            trailing ?? const _Chevron(),
          ],
        ),
      ),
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

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch(this.on);
  final bool on;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Semantics(
      toggled: on,
      enabled: false,
      child: Container(
        width: 51,
        height: 31,
        padding: const EdgeInsets.all(3),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: on ? t.colors.bgAccent : t.colors.bgControlStrong,
          borderRadius: BorderRadius.circular(20),
          boxShadow: on ? [t.compactAccentGlow] : null,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: t.colors.textMain),
          child: const SizedBox.square(dimension: 25),
        ),
      ),
    );
  }
}

class _UnitPair extends StatelessWidget {
  const _UnitPair(this.metric, this.imperial);
  final String metric, imperial;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.colors.bgControl, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          for (final label in [metric, imperial])
            Container(
              width: 48,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: label == metric ? t.colors.bgControlStrong : t.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(label, style: label == metric ? t.type.body.main : t.type.body.secondary),
            ),
        ],
      ),
    );
  }
}

class _Agent extends StatelessWidget {
  const _Agent(this.title, this.detail, {this.other = false, this.connected = false});
  final String title, detail;
  final bool other, connected;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: other ? t.colors.bgAccentSubtle : t.colors.bgControl,
              borderRadius: BorderRadius.circular(12),
            ),
            child: other
                ? Icon(Icons.add, size: 20, color: t.colors.textAccent)
                : Text(title.substring(0, 1), style: t.type.body.main),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(title, style: t.type.body.main),
                Text(detail, style: connected ? t.type.caption.accent : t.type.caption.secondary),
              ],
            ),
          ),
          if (other || connected)
            const _Chevron()
          else
            UiKitGradientSurface(
              blur: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Text('Connect', style: t.type.bodySmall.main),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgramStages extends StatelessWidget {
  const _ProgramStages({required this.week});
  final int? week;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return UiKitGradientSurface(
      blur: false,
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(week?.toString().padLeft(2, '0') ?? '—', style: t.type.h1.accent),
                const SizedBox(width: 4),
                Text('/ 12 WEEKS', style: t.type.h4.secondary),
                const Spacer(),
                if (week != null) Text('Week $week · Phase ${(week! + 3) ~/ 4} of 3', style: t.type.caption.main),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      height: 81,
                      width: 1,
                      color: t.colors.borderMain,
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 20,
                          child: Row(
                            spacing: 4,
                            children: [
                              Text('0${i + 1}', style: i == 0 ? t.type.overline.accent : t.type.overline.secondary),
                              if (week != null && i == (week! - 1) ~/ 4)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: t.colors.bgAccentSubtle,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 5),
                                    child: Text('NOW', style: t.type.overline.accent),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          spacing: 3,
                          children: [
                            for (var j = 0; j < 4; j++)
                              Expanded(
                                child: Container(
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: i * 4 + j < (week ?? 0) ? t.colors.bgAccent : t.colors.bgControl,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(['ADAPTATION', 'BUILD', 'PEAK'][i], style: i == 0 ? t.type.h4.main : t.type.h4.secondary),
                        Text('Weeks ${1 + i * 4}–${4 + i * 4}', style: t.type.caption.secondary),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
