import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ProgressMuscleCard extends StatelessWidget {
  const ProgressMuscleCard({super.key, required this.week, required this.onTap});
  final ProgressWeek week;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final muscles = week.chartMuscles;
    return WeekCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          WeekCardTitle(
            'SETS PER MUSCLE',
            subtitle:
                '${week.start == progressMonday(week.today) ? 'This' : 'Selected'} week · done / target from your plan',
          ),
          if (muscles.isEmpty) Text('No sets recorded or planned.', style: theme.type.bodySmall.secondary),
          if (muscles.isNotEmpty) ProgressMuscleGrid(muscles: muscles, weekStart: week.start),
          if (week.chartHint case final hint?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Assets.uikit.navigation.aiAgents.svg(
                    width: 20,
                    height: 20,
                    colorFilter: ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn),
                  ),
                  Expanded(child: Text(hint, style: theme.type.bodySmall.secondary)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ProgressMuscleGrid extends StatelessWidget {
  const ProgressMuscleGrid({super.key, required this.muscles, required this.weekStart});
  final List<MuscleTotal> muscles;
  final DateTime weekStart;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / MediaQuery.textScalerOf(context).scale(60)).floor().clamp(1, 5);
      final cellWidth = (constraints.maxWidth / columns).clamp(
        0.0,
        MediaQuery.textScalerOf(context).scale(60),
      );
      final gap = columns > 1 ? (constraints.maxWidth - columns * cellWidth) / (columns - 1) : 0.0;
      return Column(
        spacing: 16,
        children: [
          for (var i = 0; i < muscles.length; i += columns)
            Row(
              spacing: gap,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final muscle in muscles.skip(i).take(columns))
                  SizedBox(
                    width: cellWidth,
                    child: _MuscleRing(key: ValueKey((weekStart, muscle.name)), muscle: muscle),
                  ),
              ],
            ),
        ],
      );
    },
  );
}

class _MuscleRing extends StatelessWidget {
  const _MuscleRing({super.key, required this.muscle});
  final MuscleTotal muscle;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final fraction = muscle.target > 0 ? (muscle.sets / muscle.target).clamp(0.0, 1.0) : 0.0;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: muscle.name,
      value: '${muscle.sets} sets${muscle.target > 0 ? ' of ${muscle.target}' : ', no target'}',
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox.square(
            dimension: 52,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduced ? fraction : 0.0, end: fraction),
                  duration: reduced ? Duration.zero : const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 4,
                    strokeAlign: -1,
                    strokeCap: StrokeCap.butt,
                    trackGap: 0,
                    padding: EdgeInsets.zero,
                    color: theme.colors.bgAccent,
                    backgroundColor: theme.colors.bgAccentSubtle,
                  ),
                ),
                Center(
                  child: Text(
                    '${muscle.sets}',
                    style: theme.type.h4.main.copyWith(
                      color: muscle.sets == 0
                          ? theme.colors.textDisabled
                          : fraction == 1
                          ? theme.colors.textAccent
                          : theme.colors.textMain,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            muscle.name == 'Hamstrings' ? 'Hamstr.' : muscle.name,
            style: theme.type.caption.secondary,
            textAlign: TextAlign.center,
          ),
          Text(muscle.target > 0 ? 'of ${muscle.target}' : '—', style: theme.type.caption.accent),
        ],
      ),
    );
  }
}
