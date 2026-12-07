import 'package:flutter/widget_previews.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'dart:math' as math;

import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/video/exercise_history_session_row.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/statistics/ui_kit_panel.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutLastSession extends StatelessWidget {
  const WorkoutLastSession({super.key, required this.session, required this.sessionCount, required this.onExpand});
  final ExerciseSession session;
  final int sessionCount;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final sets = session.sets.indexed.where((entry) => entry.$2.outcome == WorkoutSetOutcome.performed).toList();
    if (sets.isEmpty) return const SizedBox.shrink();
    return Material(
      color: theme.colors.bgControl,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colors.borderMain),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 17, right: 17, top: 13, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text('Last time · ${session.dateLabel}'.toUpperCase(), style: theme.type.overline.secondary),
                LayoutBuilder(
                  builder: (_, box) {
                    final count = math.min(3, sets.length);
                    final width = (box.maxWidth - 8 * (count - 1)) / count;
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        spacing: 8,
                        children: [
                          for (final (index, set) in sets)
                            Container(
                              width: width,
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                              decoration: BoxDecoration(
                                color: theme.colors.bgControl,
                                border: Border.all(color: theme.colors.borderMain),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  Builder(
                                    builder: (_) {
                                      final result = exerciseResult(
                                        set.weightKg,
                                        set.repetitions,
                                        set.durationSec,
                                        set.distanceM,
                                      );
                                      return FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text.rich(
                                          TextSpan(
                                            style: theme.type.h3.main,
                                            text: result.value,
                                            children: [
                                              if (result.unit.isNotEmpty)
                                                TextSpan(
                                                  text: ' ${result.unit.toUpperCase()}',
                                                  style: theme.type.h4.secondary,
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  Text('Set ${index + 1}', style: theme.type.finePrint.secondary),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: Divider(height: 1, thickness: 1, color: theme.colors.borderMain),
          ),
          InkWell(
            onTap: onExpand,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
              child: Row(
                children: [
                  Expanded(child: Text('See all sessions', style: theme.type.body.accent)),
                  Text('$sessionCount', style: theme.type.caption.secondary),
                  const SizedBox(width: 8),
                  Assets.uikit.iconActionChevron.svg(
                    width: 16,
                    height: 16,
                    colorFilter: ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WorkoutListSessions extends StatelessWidget {
  const WorkoutListSessions({
    super.key,
    required this.title,
    this.image,
    required this.sessions,
    required this.bestId,
    required this.onBack,
    required this.onProgress,
  });
  final String title;
  final ImageProvider? image;
  final List<ExerciseSession> sessions;
  final String? bestId;
  final VoidCallback onBack, onProgress;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 12,
          children: [
            UiKitGradientSurface(
              blur: false,
              child: SizedBox.square(
                dimension: 44,
                child: IconButton(
                  tooltip: 'Back to exercise',
                  onPressed: onBack,
                  icon: Assets.uikit.iconActiveBack.svg(width: 20, height: 20),
                ),
              ),
            ),
            Expanded(
              child: UiKitExerciseItem(
                image: image,
                imageSize: 64,
                imageRadius: 12,
                imageSpacing: 12,
                title: title.toUpperCase(),
                titleStyle: theme.type.h2.main,
                titleMaxLines: 2,
                titlePrefix: Text('ALL SESSIONS · ${sessions.length}', style: theme.type.overline.accent),
                subtitle: '',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        UiKitPanel(
          child: Padding(
            padding: const EdgeInsets.all(1),
            child: Column(
              children: [
                for (final (index, session) in sessions.indexed) ...[
                  if (index > 0) Divider(color: theme.colors.borderMain, thickness: 1, height: 1),
                  ExerciseHistorySessionRow(
                    inListSheet: true,
                    session: session,
                    best: session.id == bestId,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onProgress,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  Assets.uikit.iconSessionTrend.svg(
                    width: 16,
                    height: 16,
                    colorFilter: ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn),
                  ),
                  Flexible(child: Text('See progress chart in Progress', style: theme.type.body.accent)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'Workout list history')
Widget workoutListHistoryPreview() {
  final session = ExerciseSession('example', DateTime(2026, 11, 13), 'Legs & glutes', const [
    WorkoutHistorySet(id: '1', outcome: WorkoutSetOutcome.performed, weightKg: 68, repetitions: 10),
  ]);
  return MaterialApp(
    home: Scaffold(
      body: Column(
        children: [
          WorkoutLastSession(session: session, sessionCount: 1, onExpand: () {}),
          WorkoutListSessions(
            title: 'Romanian deadlift',
            sessions: [session],
            bestId: null,
            onBack: () {},
            onProgress: () {},
          ),
        ],
      ),
    ),
  );
}
