import 'package:fitai/features/workouts/workout/video/exercise_history_session_row.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_progress.dart';
import 'package:fitai/uikit/components/statistics/ui_kit_panel.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class CurrentExerciseJournal extends StatelessWidget {
  const CurrentExerciseJournal({
    super.key,
    required this.state,
    required this.exercise,
    required this.model,
    required this.groupLabel,
    required this.nextHint,
    required this.onNote,
    required this.onRest,
  });
  final WorkoutViewState state;
  final WorkoutExercise exercise;
  final ExerciseSetsViewModel model;
  final String? groupLabel, nextHint;
  final VoidCallback onNote, onRest;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final item = exercise.planned;
    final photo = exercise.exercise.imageUrl;
    final note = state.workout?.executions.where((e) => e.plannedExerciseId == item.id).lastOrNull?.notes ?? item.notes;
    final history = state.exerciseHistory[exercise.exercise.id];
    final seconds = item.restSeconds;
    final active = item.sessionSets.elementAtOrNull(state.setNumber - 1);
    final editable =
        !state.isBusy &&
        state.phase == WorkoutPhase.set &&
        !state.showsRecordedSet &&
        active != null &&
        !state.listSetOutcomes.containsKey(active.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox.square(
                dimension: 72,
                child: photo == null || photo.isEmpty
                    ? ColoredBox(color: theme.colors.bgSecondary)
                    : Image(
                        image: CachedNetworkImageProvider(photo),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(color: theme.colors.bgSecondary),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    [
                      if (groupLabel != null) groupLabel!,
                      '${groupLabel == null ? 'Set' : 'Round'} ${state.setNumber} of ${state.totalSets}',
                    ].join(' · ').toUpperCase(),
                    style: theme.type.overline.accent,
                  ),
                  Text(exercise.exercise.name.toUpperCase(), style: theme.type.h2.main),
                  InkWell(
                    onTap: state.isBusy ? null : onNote,
                    child: Row(
                      spacing: 4,
                      children: [
                        Assets.uikit.iconActivePen.svg(width: 12, height: 12),
                        Flexible(
                          child: Text(
                            note == null || note.isEmpty ? 'Add a note' : note,
                            style: theme.type.caption.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        UiKitPanel(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: ExerciseSetsView(
              blurActions: false,
              viewModel: model,
              listStyle: true,
              highlightCurrent: true,
              showRest: true,
              restEnabled: seconds > 0,
              restLabel: seconds == 0
                  ? 'Rest off'
                  : 'Rest ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, "0")}',
              onRest: onRest,
            ),
          ),
        ),
        if (nextHint != null) ...[
          const SizedBox(height: 8),
          Row(
            spacing: 8,
            children: [
              SizedBox(
                width: 20,
                height: 16,
                child: Center(
                  child: RotatedBox(
                    quarterTurns: 1,
                    child: Assets.uikit.swapVertical.svg(
                      width: 16,
                      height: 16,
                      colorFilter: ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn),
                    ),
                  ),
                ),
              ),
              Expanded(child: Text(nextHint!, style: theme.type.bodySmall.secondary)),
            ],
          ),
        ],
        if (history != null && history.sessions.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text('HISTORY', style: theme.type.h2.main),
          const SizedBox(height: 12),
          UiKitPanel(
            child: Padding(
              padding: const EdgeInsets.all(1),
              child: Column(
                children: [
                  for (final session in history.sessions) ...[
                    if (session != history.sessions.first) Divider(height: 1, color: theme.colors.borderMain),
                    ExerciseHistorySessionRow(
                      session: session,
                      best: history.bestWorkoutId == session.id,
                      onSelect: editable ? model.recallSet : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
