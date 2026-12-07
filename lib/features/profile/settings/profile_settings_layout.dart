import 'package:fitai/features/profile/domain/model/profile_units.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/home/home/home_program_header.dart';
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
    this.units = const ProfileUnits(),
    this.onSelectUnit,
    this.name,
    this.photo,
    this.email,
    this.birthday,
    this.sex,
    this.height,
    this.weight,
    this.program = const FutureResult.empty(),
    this.onRetryProgram,
    this.subscription,
    this.connectedAgent,
    this.agentUpdate,
  });
  final ProfileUnits units;
  final void Function(ProfileUnit, bool)? onSelectUnit;
  final ProfileSection section;
  final VoidCallback onBack, onDelete;
  final ImageProvider? photo;
  final String? name, email, birthday, sex, height, weight, subscription, connectedAgent, agentUpdate;
  final FutureResult<TrainingProgram> program;
  final VoidCallback? onRetryProgram;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final edit = section == ProfileSection.edit;
    final isProgram = section == ProfileSection.program;
    final privacy = section == ProfileSection.privacy;
    final unitsPage = section == ProfileSection.units;
    final settingsHeader = privacy || unitsPage || edit;
    final titledBar = isProgram || settingsHeader;
    final plan = program.result;
    final weeks = plan?.durationWeeks ?? 0;
    final workouts = plan?.counts.total ?? 0;
    final showFrequency = weeks > 0 && workouts > 0 && workouts % weeks == 0;
    final eyebrow = switch (section) {
      ProfileSection.membership => 'ACCOUNT',

      _ => null,
    };
    return UiKitScaffold(
      appBar: UiKitAppBar(
        toolbarHeight: titledBar
            ? (settingsHeader ? 78.0 : 66.0) +
                  (MediaQuery.textScalerOf(context).scale(32) - 32).clamp(0.0, double.infinity)
            : 68,
        titleSpacing: titledBar ? 0 : null,
        title: titledBar
            ? Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (settingsHeader)
                      Text(edit ? 'PROFILE' : (privacy ? 'ACCOUNT' : 'PREFERENCES'), style: t.type.overline.accent)
                    else if (plan != null)
                      Text(
                        '$weeks WEEKS${showFrequency ? ' · ${workouts ~/ weeks}× PER WEEK' : ''}',
                        style: t.type.overline.accent,
                      ),
                    if (settingsHeader) const SizedBox(height: 6),
                    Text(
                      (isProgram ? plan?.title ?? section.title : section.title).toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.type.h2.main,
                    ),
                  ],
                ),
              )
            : null,
        leadingWidth: titledBar ? 72 : 76,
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
              if (!titledBar) Text(section.title.toUpperCase(), style: t.type.h1.main),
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
      const SizedBox(height: 4),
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
      const _Label('About you', gap: 24),
      _Group([
        _Entry('Name', value: name ?? '—'),
        _Entry('Email', value: email ?? '—'),
        _Entry('Date of birth', value: birthday ?? '—'),
        _Entry('Sex', value: sex ?? '—'),
      ]),
      const _Label('Body', gap: 24),
      _Group([_Entry('Height', value: height ?? '—'), _Entry('Weight', value: weight ?? '—')]),
    ];
  }

  List<Widget> _program(BuildContext context) => [
    const SizedBox(height: 16),
    if (program.result case final plan?)
      HomeProgramProgress(program: plan, showHeading: false)
    else if (program.isRejected)
      TextButton(onPressed: onRetryProgram, child: const Text('Could not load program · Retry'))
    else if (program.isFulfilled)
      Text('No active program', style: UiKitTheme.of(context).type.body.secondary),
    if (program.result != null) ...[
      const SizedBox(height: 32),
      const _Group([
        _Entry('Change program', detail: 'Pick a new plan — history stays', icon: Icons.autorenew),
        _Entry('Restart program', detail: 'Start again from week 1', icon: Icons.restart_alt),
      ]),
    ],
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
    const SizedBox(height: 4),
    const _Group([
      _Entry('Privacy policy'),
      _Entry('Terms of use'),
    ]),
    const SizedBox(height: 24),
    const _Group([_Entry('Export my data', detail: 'Workouts and history as a file')]),
    const SizedBox(height: 24),
    _Group([
      _Entry(
        'Delete account',
        detail: 'Removes all workouts and progress',
        leading: Assets.uikit.iconActionDelete.svg(
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(UiKitTheme.of(context).colors.textError, BlendMode.srcIn),
        ),
        destructive: true,
        onTap: onDelete,
        trailing: const SizedBox.shrink(),
      ),
    ]),
  ];
  List<Widget> _units(BuildContext context) => [
    const SizedBox(height: 4),
    _Group([
      for (final unit in ProfileUnit.values)
        _Entry(
          unit.title,
          vertical: 8,
          rightInset: 12,
          trailing: _UnitPair(unit, units: units, onChanged: onSelectUnit),
        ),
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
    this.leading,
    this.trailing,
    this.destructive = false,
    this.onTap,
    this.vertical = 12,
    this.rightInset = 16,
  });
  final String title;
  final String? detail, value;
  final IconData? icon;
  final Widget? leading, trailing;
  final bool destructive;
  final VoidCallback? onTap;
  final double vertical, rightInset;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(left: 16, right: rightInset, top: vertical, bottom: vertical),
        child: Row(
          spacing: 12,
          children: [
            ?leading,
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
  const _UnitPair(this.unit, {required this.units, required this.onChanged});
  final ProfileUnit unit;
  final ProfileUnits units;
  final void Function(ProfileUnit, bool)? onChanged;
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
          for (final imperial in [false, true])
            Semantics(
              button: true,
              selected: units.isImperial(unit) == imperial,
              child: Material(
                color: units.isImperial(unit) == imperial ? t.colors.bgControlStrong : t.transparent,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onChanged == null ? null : () => onChanged!(unit, imperial),
                  child: Container(
                    width: 48,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      imperial ? unit.imperial : unit.metric,
                      style: units.isImperial(unit) == imperial ? t.type.body.main : t.type.body.secondary,
                    ),
                  ),
                ),
              ),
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
