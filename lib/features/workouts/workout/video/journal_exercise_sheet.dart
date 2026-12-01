import 'package:fitai/features/workouts/workout/list/workout_list_sessions.dart';
import 'package:flutter/widget_previews.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_sheet_exercise_header.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

enum JournalExerciseAction { note, skip, delete, progress }

Future<JournalExerciseAction?> showJournalExerciseSheet(
  BuildContext context,
  WorkoutExercise exercise,
  String? label, {
  required bool hasNote,
  JournalHistory? history,
  Future<JournalHistory>? pendingHistory,
}) => showUiKitModalBottomSheet<JournalExerciseAction>(
  context: context,
  backgroundColor: UiKitTheme.of(context).transparent,
  isScrollControlled: true,
  barrierColor: UiKitTheme.of(context).colors.bgOverlay,
  barrierBlurSigma: 4,
  opaqueSheetInsets: UiKitTheme.of(context).colors.bgSecondary.a == 1
      ? UiKitBottomSheet.confirmationOpaqueInsets
      : null,
  waitForDismissal: true,
  builder: (_) {
    Widget sheet(JournalHistory? data) => JournalExerciseSheet(
      exercise: exercise,
      label: label,
      hasNote: hasNote,
      history: data,
      imageRadius: history != null || pendingHistory != null ? 12 : 16,
    );
    if (pendingHistory == null) return sheet(history);
    return FutureBuilder<JournalHistory>(
      initialData: history,
      future: pendingHistory,
      builder: (_, snapshot) => sheet(snapshot.data),
    );
  },
);

class JournalExerciseSheet extends StatefulWidget {
  const JournalExerciseSheet({
    super.key,
    required this.exercise,
    this.label,
    this.history,
    this.imageRadius = 16,
    required this.hasNote,
  });
  final WorkoutExercise exercise;
  final String? label;
  final bool hasNote;
  final double imageRadius;
  final JournalHistory? history;

  @override
  State<JournalExerciseSheet> createState() => _JournalExerciseSheetState();
}

class _JournalExerciseSheetState extends State<JournalExerciseSheet> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final sessions =
        widget.history?.sessions.where((s) => !s.skipped && s.performed.isNotEmpty).toList() ??
        const <ExerciseSession>[];
    final sets = exercise.planned.sessionSets;
    final target = sets.firstOrNull;
    final result = exerciseResult(
      target?.targetWeightKg,
      target?.minReps ?? target?.maxReps,
      target?.targetDurationSec,
      target?.targetDistanceM,
    );
    final url = exercise.exercise.imageUrl;
    return PopScope(
      canPop: !expanded,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && expanded) setState(() => expanded = false);
      },
      child: UiKitBottomSheet(
        confirmation: true,
        boundedBlur: true,
        blurSigma: 0,
        handleSpacing: expanded ? 8 : 16,
        bottomPadding: 41,
        child: expanded && sessions.isNotEmpty
            ? WorkoutListSessions(
                title: exercise.exercise.name,
                sessions: sessions,
                bestId: widget.history?.bestWorkoutId,
                onBack: () => setState(() => expanded = false),
                onProgress: () => Navigator.pop(context, JournalExerciseAction.progress),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  UiKitSheetExerciseHeader(
                    title: exercise.exercise.name,
                    imageRadius: widget.imageRadius,
                    label: widget.label,
                    description: [
                      '${sets.length} ${sets.length == 1 ? 'set' : 'sets'}',
                      if (target != null) '${result.value} ${result.unit}'.trim(),
                    ].join(' · '),
                    image: url == null || url.isEmpty ? null : CachedNetworkImageProvider(url),
                  ),
                  if (sessions.isNotEmpty)
                    WorkoutLastSession(
                      session: sessions.first,
                      sessionCount: sessions.length,
                      onExpand: () => setState(() => expanded = true),
                    ),
                  UiKitSheetActions<JournalExerciseAction>(
                    withChevrons: true,
                    onSelected: (action) => Navigator.pop(context, action),
                    actions: [
                      UiKitSheetAction(
                        value: JournalExerciseAction.note,
                        label: widget.hasNote ? 'Edit note' : 'Add note',
                        description: 'Visible next time you do it',
                        iconAsset: Assets.uikit.iconActivePen.path,
                      ),
                      UiKitSheetAction(
                        value: JournalExerciseAction.skip,
                        label: 'Skip exercise',
                        description: 'Mark all its sets as skipped',
                        iconAsset: Assets.uikit.iconSkipExercise.path,
                      ),
                      UiKitSheetAction(
                        value: JournalExerciseAction.delete,
                        label: 'Delete exercise',
                        description: 'Remove it and its sets from this workout',
                        iconAsset: Assets.uikit.iconActionDelete.path,
                        destructive: true,
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

@Preview(name: 'Exercise journal menu')
Widget journalExercisePreview() => JournalExerciseSheet(
  exercise: const WorkoutExercise(
    PlannedExercise(id: 'plan', exerciseId: 'exercise', position: 0, sets: []),
    Exercise(id: 'exercise', name: 'Romanian deadlift', measurementType: 'reps', categoryId: 0, muscles: []),
  ),
  hasNote: false,
);
