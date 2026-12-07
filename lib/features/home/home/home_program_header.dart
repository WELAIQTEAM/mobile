import 'dart:math' as math;

import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/home/home/home_program_phases.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class HomeProgramHeader extends StatelessWidget {
  const HomeProgramHeader({
    super.key,
    required this.insets,
    required this.program,
    this.openPrograms = const [],
    this.onSelectProgram,
    required this.onAdd,
    required this.loaded,
    this.hasLiveBanner = false,
    this.finishedThisWeek = 0,
  });
  // Legacy labels used by Journal and Progress.
  static const title = 'FULL BODY\nSTRENGTH';
  static const weekLabel = 'WEEK 1 OF 12';
  static const weeklyTarget = 3;

  final int finishedThisWeek;
  final EdgeInsets insets;
  final TrainingProgram? program;
  final List<TrainingProgram> openPrograms;
  final ValueChanged<String>? onSelectProgram;
  final VoidCallback onAdd;
  final bool loaded, hasLiveBanner;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final scale = MediaQuery.sizeOf(context).width / 393;
    final p = program;
    final titleStyle = theme.type.programHero.main;
    final programChip = p == null
        ? const SizedBox.shrink()
        : UiKitGradientSurface(
            child: Padding(
              padding: const EdgeInsets.only(left: 7, right: 17, top: 5.5, bottom: 5.5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: theme.colors.bgAccent,
                    child: Assets.uikit.navigation.aiAgents.svg(
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(theme.colors.textMain, BlendMode.srcIn),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your program', style: theme.type.bodySmall.accent),
                        Text(p.title, style: theme.type.caption.main, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
    return Stack(
      children: [
        Positioned(
          top: -6 * scale,
          left: 0,
          right: 0,
          child: Assets.home.coach.image(excludeFromSemantics: true, fit: BoxFit.fitWidth),
        ),
        Positioned(
          top: 350 * scale,
          height: 169 * scale,
          left: 0,
          right: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [theme.colors.bgMain.withValues(alpha: 0), theme.colors.bgMain, theme.colors.bgMain],
                stops: const [0, .5, 1],
              ),
            ),
          ),
        ),
        if (p != null && p.phases.isNotEmpty)
          Positioned(
            left: insets.left,
            right: insets.right,
            bottom: 0,
            height: 164,
            child: CustomPaint(
              painter: _PhaseGlow(theme.colors.bgAccent.withValues(alpha: .07), theme.journalCoolGlow),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(
            left: insets.left + 16,
            right: insets.right + 16,
            top: insets.top + (hasLiveBanner ? 124 : 12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (p != null)
                    Flexible(
                      child: openPrograms.length < 2
                          ? programChip
                          : PopupMenuButton<String>(
                              tooltip: 'Choose program',
                              initialValue: p.id,
                              onSelected: onSelectProgram,
                              itemBuilder: (_) => [
                                for (final option in openPrograms)
                                  PopupMenuItem(value: option.id, child: Text(option.title)),
                              ],
                              child: programChip,
                            ),
                    ),
                  const SizedBox(width: 8),
                  UiKitGradientSurface(
                    child: IconButton(
                      tooltip: 'Add program',
                      style: IconButton.styleFrom(
                        fixedSize: const Size.square(44),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: onAdd,
                      icon: Assets.uikit.iconActivePlus.svg(width: 24, height: 24),
                    ),
                  ),
                ],
              ),
              SizedBox(height: math.max(16, (hasLiveBanner ? 48 : 156) * scale)),
              if (p != null) ...[
                Text(
                  openPrograms.isEmpty
                      ? 'PROGRAM 1'
                      : 'PROGRAM ${openPrograms.indexWhere((item) => item.id == p.id) + 1}',
                  style: theme.type.overline.accent,
                ),
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: 2 * MediaQuery.textScalerOf(context).scale(titleStyle.fontSize!) * titleStyle.height!,
                  ),
                  child: Text(p.title.toUpperCase(), style: titleStyle),
                ),
                const SizedBox(height: 12),
                Text(
                  'A structured program with exercises and a plan. Follow it weekly and we will tailor it to your progress.',
                  style: theme.type.body.main,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final label in [
                      '${p.durationWeeks} weeks',
                      if (p.durationWeeks > 0 && p.counts.total > 0 && p.counts.total % p.durationWeeks == 0)
                        '${p.counts.total ~/ p.durationWeeks} × per week'
                      else
                        '${p.counts.total} workouts',
                    ])
                      UiKitGradientSurface(
                        blur: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                          child: Text(label, style: theme.type.caption.main),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 32),
                HomeProgramProgress(program: p, finishedThisWeek: finishedThisWeek),
                const SizedBox(height: 32),
              ] else if (loaded)
                Text('BUILD A NEW PROGRAM', style: theme.type.h1.main),
            ],
          ),
        ),
      ],
    );
  }
}

class HomeProgramProgress extends StatelessWidget {
  const HomeProgramProgress({super.key, required this.program, this.showHeading = true, this.finishedThisWeek = 0});
  final int finishedThisWeek;
  final bool showHeading;
  static const _inset = 17.0;
  final TrainingProgram program;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final p = program;
    final phase = p.currentPhase;
    final week = p.currentWeek;
    final current = phase == null || phase < 1 ? null : p.phases.elementAtOrNull(phase - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeading) ...[
          Text(
            current == null ? 'PROGRAM OVERVIEW' : 'PHASE $phase · ${current.title.toUpperCase()}',
            style: theme.type.h2.main,
          ),
          const SizedBox(height: 12),
        ],
        UiKitGradientSurface(
          radius: 22,
          panel: true,
          blur: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: _inset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _inset),
                  child: Wrap(
                    spacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            if (week != null)
                              TextSpan(text: week.toString().padLeft(2, '0'), style: theme.type.h1.accent),
                            TextSpan(
                              text: '${week == null ? "" : " / "}${p.durationWeeks} WEEKS',
                              style: theme.type.h4.secondary,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          week == null
                              ? (p.status == 'scheduled'
                                    ? 'Starts ${p.startDate.toIso8601String().split("T").first}'
                                    : '${p.counts.finished} workouts finished')
                              : finishedThisWeek > 0 &&
                                    p.durationWeeks > 0 &&
                                    p.counts.total >= p.durationWeeks &&
                                    p.counts.total % p.durationWeeks == 0
                              ? 'Week $week · $finishedThisWeek of ${p.counts.total ~/ p.durationWeeks} workouts'
                              : 'Week $week${phase == null ? "" : " · Phase $phase of ${p.phases.length}"}',
                          style: theme.type.caption.main,
                        ),
                      ),
                    ],
                  ),
                ),
                if (p.phases.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  HomeProgramPhases(program: p, horizontalInset: _inset, showDividers: showHeading),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// The two Figma glows are static ellipses behind the phase panel.
class _PhaseGlow extends CustomPainter {
  const _PhaseGlow(this.accent, this.cool);
  final Color accent, cool;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height - 68;
    void drawGlow(double centerX, double radius, Color color) {
      canvas.save();
      canvas.translate(centerX, centerY);
      canvas.scale(radius, 68);
      const bounds = Rect.fromLTRB(-1, -1, 1, 1);
      final gradient = RadialGradient(colors: [color, color.withValues(alpha: 0)]);
      canvas.drawOval(bounds, Paint()..shader = gradient.createShader(bounds));
      canvas.restore();
    }

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    drawGlow(size.width * .255, 166, accent);
    drawGlow(size.width * .785, 146, cool);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PhaseGlow old) => old.accent != accent || old.cool != cool;
}

@Preview(name: 'Program header', size: Size(393, 780))
Widget programHeaderPreview() => Material(
  child: HomeProgramHeader(insets: EdgeInsets.zero, program: null, loaded: true, onAdd: () {}),
);
