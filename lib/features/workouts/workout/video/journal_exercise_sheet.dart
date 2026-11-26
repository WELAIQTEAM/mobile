import 'package:flutter/widget_previews.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_sheet_exercise_header.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';

enum JournalExerciseAction { note, replace, skip, delete, progress }

Future<JournalExerciseAction?> showJournalExerciseSheet(
  BuildContext context,
  WorkoutExercise exercise,
  String? label,
  Future<JournalHistory> Function() load, {
  required bool hasNote,
}) => showUiKitModalBottomSheet<JournalExerciseAction>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  barrierColor: WorkoutColors.sheetBarrier,
  barrierBlurSigma: 4,
  waitForDismissal: true,
  builder: (_) => JournalExerciseSheet(exercise: exercise, label: label, load: load, hasNote: hasNote),
);

class JournalExerciseSheet extends StatefulWidget {
  const JournalExerciseSheet({
    super.key,
    required this.exercise,
    this.label,
    required this.load,
    required this.hasNote,
  });
  final WorkoutExercise exercise;
  final String? label;
  final bool hasNote;
  final Future<JournalHistory> Function() load;
  @override
  State<JournalExerciseSheet> createState() => _JournalExerciseSheetState();
}

class _JournalExerciseSheetState extends State<JournalExerciseSheet> {
  late Future<JournalHistory> request = widget.load();
  bool expanded = false;
  void back() => setState(() => expanded = false);
  void select(JournalExerciseAction a) => Navigator.pop(context, a);
  @override
  Widget build(BuildContext context) => FutureBuilder<JournalHistory>(
    future: request,
    builder: (context, snapshot) {
      final sessions = snapshot.data?.sessions ?? const <ExerciseSession>[];
      final item = widget.exercise;
      final sets = item.planned.sessionSets;
      final target = sets.firstOrNull;
      final result = exerciseResult(
        target?.targetWeightKg,
        target?.minReps ?? target?.maxReps,
        target?.targetDurationSec,
        target?.targetDistanceM,
      );
      final url = item.exercise.imageUrl;
      return PopScope(
        canPop: !expanded,
        onPopInvokedWithResult: (popped, _) {
          if (!popped && expanded) back();
        },
        child: UiKitBottomSheet(
          color: WorkoutColors.actionSheet,
          boundedBlur: true,
          handleSpacing: 16,
          child: AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: Alignment.bottomCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                if (!expanded) ...[
                  UiKitSheetExerciseHeader(
                    title: item.exercise.name,
                    label: widget.label,
                    description: [
                      '${sets.length} ${sets.length == 1 ? 'set' : 'sets'}',
                      if (target != null) '${result.value} ${result.unit}'.trim(),
                    ].join(' · '),
                    image: url == null || url.isEmpty ? null : CachedNetworkImageProvider(url),
                  ),
                  if (snapshot.connectionState == ConnectionState.done)
                    Material(
                      color: WorkoutColors.white.withValues(alpha: .05),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: const BorderSide(color: WorkoutColors.divider),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: snapshot.hasError
                          ? TextButton(
                              onPressed: () => setState(() => request = widget.load()),
                              child: const Text('Retry history'),
                            )
                          : sessions.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No previous sessions', style: WorkoutText.caption),
                            )
                          : _LastSession(
                              session: sessions.first,
                              count: sessions.length,
                              onExpand: () => setState(() => expanded = true),
                            ),
                    ),
                  UiKitSheetActions<JournalExerciseAction>(
                    onSelected: select,
                    actions: [
                      UiKitSheetAction(
                        value: JournalExerciseAction.note,
                        label: widget.hasNote ? 'Edit note' : 'Add note',
                        description: 'Visible next time you do it',
                        iconAsset: Assets.uikit.iconActivePen.path,
                      ),
                      UiKitSheetAction(
                        value: JournalExerciseAction.replace,
                        label: 'Replace exercise',
                        description: 'Swap for a similar movement',
                        iconAsset: Assets.uikit.iconActionReplace.path,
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
                ] else ...[
                  Row(
                    spacing: 12,
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'Back to exercise',
                        onPressed: back,
                        style: IconButton.styleFrom(
                          fixedSize: const Size.square(44),
                          backgroundColor: WorkoutColors.chipFill,
                          side: const BorderSide(color: WorkoutColors.chipBorder),
                        ),
                        icon: Assets.uikit.iconActiveBack.svg(width: 20, height: 20),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ALL SESSIONS · ${sessions.length}', style: WorkoutText.workoutDay),
                            Text(item.exercise.name.toUpperCase(), style: WorkoutText.journalTitle),
                          ],
                        ),
                      ),
                    ],
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: WorkoutColors.panel,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: WorkoutColors.panelBorder),
                    ),
                    child: Column(
                      children: [
                        for (final (i, s) in sessions.indexed) ...[
                          if (i > 0) const Divider(height: 1, thickness: 1, color: WorkoutColors.divider),
                          _SessionRow(s, s.id == snapshot.data?.bestWorkoutId),
                        ],
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => select(JournalExerciseAction.progress),
                    icon: const Icon(Icons.trending_up, size: 16, color: WorkoutColors.accent),
                    label: Text('See progress chart in Progress', style: WorkoutText.historyLink),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _LastSession extends StatelessWidget {
  const _LastSession({required this.session, required this.count, required this.onExpand});
  final ExerciseSession session;
  final int count;
  final VoidCallback onExpand;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 17, right: 17, top: 15, bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text('LAST TIME · ${session.dateLabel.toUpperCase()}', style: WorkoutText.historyEyebrow),
            if (session.sets.isEmpty)
              Text(session.skipped ? 'Exercise skipped' : 'No recorded sets', style: WorkoutText.caption)
            else
              LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final (i, s) in session.sets.indexed)
                        Container(
                          width: (box.maxWidth - 16) / 3,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: WorkoutColors.white.withValues(alpha: .06),
                            border: Border.all(color: WorkoutColors.divider),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              if (s.outcome == WorkoutSetOutcome.skipped)
                                Text('Skipped', style: WorkoutText.caption)
                              else
                                Builder(
                                  builder: (_) {
                                    final v = exerciseResult(s.weightKg, s.repetitions, s.durationSec, s.distanceM);
                                    return FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text.rich(
                                        TextSpan(
                                          text: v.value,
                                          style: WorkoutText.workoutRowTitle,
                                          children: [
                                            TextSpan(text: ' ${v.unit.toUpperCase()}', style: WorkoutText.historyUnit),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              Text('Set ${i + 1}', style: WorkoutText.skippedRounds),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 17),
        child: Divider(height: 1, color: WorkoutColors.divider),
      ),
      InkWell(
        onTap: onExpand,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
          child: Row(
            spacing: 8,
            children: [
              Expanded(child: Text('See all sessions', style: WorkoutText.historyLink)),
              Text('$count', style: WorkoutText.caption),
              const Icon(Icons.chevron_right, size: 16, color: WorkoutColors.accent),
            ],
          ),
        ),
      ),
    ],
  );
}

class _SessionRow extends StatelessWidget {
  const _SessionRow(this.session, this.best);
  final ExerciseSession session;
  final bool best;
  @override
  Widget build(BuildContext context) {
    final skipped = session.sets.length - session.performed.length;
    Widget chip(String label, {bool badge = false}) => Container(
      padding: EdgeInsets.symmetric(horizontal: badge ? 10 : 12, vertical: badge ? 6 : 8),
      decoration: BoxDecoration(
        color: best ? WorkoutColors.badge : WorkoutColors.chipFill,
        border: Border.all(color: best ? WorkoutColors.accent.withValues(alpha: .45) : WorkoutColors.chipBorder),
        borderRadius: BorderRadius.circular(100),
      ),
      child: badge
          ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                const Icon(Icons.star, size: 12, color: WorkoutColors.accent),
                Text(label, style: WorkoutText.workoutDay),
              ],
            )
          : Text(label, style: best ? WorkoutText.sectionAction : WorkoutText.pillLabel),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(session.dateLabel, style: WorkoutText.restCardTitle),
                    Text(session.title, style: WorkoutText.caption),
                  ],
                ),
              ),
              if (best) chip('PERSONAL BEST', badge: true),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final s in session.performed)
                Builder(
                  builder: (_) {
                    final v = exerciseResult(s.weightKg, s.repetitions, s.durationSec, s.distanceM);
                    return chip('${v.value} ${v.unit.replaceFirst('kg ×', '×')}'.trim());
                  },
                ),
              if (skipped > 0 || session.skipped)
                Text(skipped > 0 ? '$skipped skipped' : 'Exercise skipped', style: WorkoutText.caption),
            ],
          ),
        ],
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
  load: () async => (sessions: <ExerciseSession>[], bestWorkoutId: null),
);
