import 'package:flutter/widget_previews.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/uikit/components/statistics/ui_kit_panel.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ExerciseHistorySessionRow extends StatelessWidget {
  const ExerciseHistorySessionRow({
    super.key,
    required this.session,
    required this.best,
    this.onSelect,
    this.inListSheet = false,
  });
  final ExerciseSession session;
  final bool best;
  final bool inListSheet;
  final ValueChanged<WorkoutHistorySet>? onSelect;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final skipped = session.sets.length - session.performed.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: inListSheet ? 2 : 4,
                  children: [
                    Text(session.dateLabel, style: theme.type.body.main),
                    Text(session.title, style: theme.type.caption.secondary),
                  ],
                ),
              ),
              if (best)
                Container(
                  padding: inListSheet
                      ? const EdgeInsets.only(left: 8, right: 12, top: 4, bottom: 4)
                      : const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colors.bgAccentSubtle,
                    border: Border.all(color: theme.colors.borderAccent),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: inListSheet
                      ? Text('★ PERSONAL BEST', style: theme.type.overline.accent)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 3,
                          children: [
                            Icon(Icons.star, size: 12, color: theme.colors.textAccent),
                            Text('PERSONAL BEST', style: theme.type.overline.accent),
                          ],
                        ),
                ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final set in session.performed)
                UiKitGradientSurface(
                  blur: false,
                  child: _chip(context, set),
                ),
              if (skipped > 0 || session.skipped)
                Text(skipped > 0 ? '$skipped skipped' : 'Exercise skipped', style: theme.type.caption.secondary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, WorkoutHistorySet set) {
    final label = Padding(
      padding: EdgeInsets.symmetric(horizontal: inListSheet ? 13 : 12, vertical: 9),
      child: Text(_label(set), style: UiKitTheme.of(context).type.caption.main),
    );
    final select = onSelect;
    if (select == null) return label;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          FocusScope.of(context).unfocus();
          select(set);
        },
        child: label,
      ),
    );
  }

  String _label(WorkoutHistorySet s) {
    final v = exerciseResult(s.weightKg, s.repetitions, s.durationSec, s.distanceM);
    return '${v.value} ${v.unit.replaceFirst("kg ×", "×")}'.trim();
  }
}

@Preview(name: 'Exercise set history')
Widget exerciseSetHistoryPreview() => MaterialApp(
  home: Scaffold(
    body: Center(
      child: UiKitPanel(
        child: ExerciseHistorySessionRow(
          session: ExerciseSession('example', DateTime(2026, 11, 20), 'Legs & glutes · Week 3', const [
            WorkoutHistorySet(id: '1', outcome: WorkoutSetOutcome.performed, weightKg: 72, repetitions: 10),
            WorkoutHistorySet(id: '2', outcome: WorkoutSetOutcome.skipped),
          ]),
          best: true,
          onSelect: (_) {},
        ),
      ),
    ),
  ),
);
