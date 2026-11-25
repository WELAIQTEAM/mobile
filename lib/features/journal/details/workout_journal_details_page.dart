import 'dart:math' as math;
import 'package:fitai/features/journal/journal_typography.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_sheet_exercise_header.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/journal/details/journal_exercise_log.dart';
import 'package:fitai/features/journal/details/journal_share_view.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/journal/details/workout_journal_details_view_model.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_active_exercise_card.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';

class WorkoutJournalDetailsPage extends StatefulWidget with HasInitialParams {
  const WorkoutJournalDetailsPage({super.key, required this.initialParams});
  @override
  final WorkoutJournalDetailsInitialParams initialParams;
  @override
  State<WorkoutJournalDetailsPage> createState() => _WorkoutJournalDetailsPageState();
}

class _WorkoutJournalDetailsPageState extends State<WorkoutJournalDetailsPage>
    with
        ViewModelStateMixinAuto<
          WorkoutJournalDetailsViewState,
          WorkoutJournalDetailsViewModel,
          WorkoutJournalDetailsPage
        > {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) {
      if (state.mode == JournalDetailsMode.share && state.workout != null) {
        return JournalShareView(state: state, onDone: viewModel.navigateBack, onError: viewModel.showError);
      }
      return JournalDetailsLayout(
        state: state,
        onBack: viewModel.navigateBack,
        onLoad: viewModel.load,
        onSave: viewModel.save,
        onChange: viewModel.changeSet,
        onNote: viewModel.changeNote,
        onShare: viewModel.openShare,
      );
    },
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class JournalDetailsLayout extends StatelessWidget {
  const JournalDetailsLayout({
    super.key,
    required this.state,
    required this.onBack,
    required this.onLoad,
    required this.onSave,
    required this.onShare,
    required this.onChange,
    required this.onNote,
  });
  final WorkoutJournalDetailsViewState state;
  final VoidCallback onBack, onLoad, onSave, onShare;
  final EditJournalSet onChange;
  final void Function(WorkoutExerciseExecution, String) onNote;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context), w = state.workout;
    final review = state.mode == JournalDetailsMode.review;
    final date = w?.startedAt ?? w?.finishedAt ?? w?.scheduledDate;
    final label = [
      if (review && w != null) w.title,
      if (date != null) journalEditorDate(date),
    ].join(' · ').toUpperCase();
    return PopScope(
      canPop: !state.saving,
      child: UiKitScaffold(
        backgroundColor: theme.workoutHeaderSurface,
        appBar: UiKitAppBar(
          onBack: state.saving ? null : onBack,
          toolbarHeight: 70,
          leadingWidth: 72,
          titleSpacing: 0,
          backButton: UiKitGradientSurface(
            child: IconButton(
              tooltip: 'Back',
              onPressed: state.saving ? null : onBack,
              icon: const Icon(Icons.chevron_left, size: 21),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            ),
          ),
          backgroundColor: theme.workoutHeaderSurface,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: theme.text.videoEyebrow, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                review ? 'REVIEW LOG' : (w?.title ?? 'Workout').toUpperCase(),
                style: theme.text.collapsedProgramTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: [
            if (!review && w != null)
              UiKitGradientSurface(
                child: IconButton(
                  tooltip: 'Workout actions',
                  icon: Assets.uikit.iconExerciseMore.svg(width: 20, height: 20),
                  onPressed: state.showSave
                      ? null
                      : () async {
                          final image = w.exercises.firstOrNull?.imageUrl;
                          final choice = await showUiKitActionSheet<String>(
                            context: context,
                            header: UiKitSheetExerciseHeader(
                              title: w.title,
                              label: date == null ? null : journalEditorDate(date),
                              description: 'Choose an action for this workout.',
                              image: image == null || image.isEmpty ? null : CachedNetworkImageProvider(image),
                            ),
                            actions: [
                              UiKitSheetAction(
                                value: 'add',
                                label: 'Add exercise',
                                description: 'Log a movement you didn’t track',
                                iconAsset: Assets.uikit.iconActivePlus.path,
                                enabled: false,
                              ),
                              UiKitSheetAction(
                                value: 'share',
                                label: 'Share workout',
                                description: 'Make a story card to share',
                                iconAsset: Assets.uikit.iconActionReplace.path,
                              ),
                              UiKitSheetAction(
                                value: 'exclude',
                                label: 'Exclude from stats',
                                description: 'Keep it in history, but don’t count it',
                                iconAsset: Assets.uikit.iconSkippedSet.path,
                                destructive: true,
                                enabled: false,
                              ),
                            ],
                          );
                          if (context.mounted && choice == 'share') onShare();
                        },
                ),
              ),
          ],
        ),
        bodyBuilder: (context, insets) {
          if (state.isLoading) return const Center(child: CircularProgressIndicator());
          if (w == null || state.hasError) {
            return Center(
              child: TextButton(onPressed: onLoad, child: const Text('Retry')),
            );
          }
          final groups = state.groups;
          return Stack(
            children: [
              ListView(
                padding: EdgeInsets.only(
                  top: insets.top + 8,
                  left: insets.left + 16,
                  right: insets.right + 16,
                  bottom: insets.bottom + (state.showSave ? 96 : 24),
                ),
                children: [
                  JournalMetrics(state: state),
                  if (review) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(color: theme.glassDivider, borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        spacing: 10,
                        children: [
                          Icon(Icons.edit_outlined, size: 14, color: theme.accent),
                          Expanded(
                            child: Text(
                              'Tap any number to fix weight or reps. Skipped sets aren’t counted, tick them if you did them.',
                              style: theme.text.journalEditHint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  for (var i = 0; i < groups.length; i++) ...[
                    if (i == 0 || groups[i - 1].section != groups[i].section) ...[
                      const SizedBox(height: 20),
                      Text(
                        groups[i].section == 'Main' ? 'MAIN WORKOUT' : groups[i].section.toUpperCase(),
                        style: theme.text.workoutSection,
                      ),
                    ],
                    const SizedBox(height: 8),
                    _group(context, groups[i]),
                  ],
                  if (!review) ...[
                    const SizedBox(height: 28),
                    const UiKitButton.glass(label: '+  Add exercise', onPressed: null),
                  ],
                ],
              ),
              Positioned(
                left: insets.left,
                right: insets.right,
                bottom: 0,
                child: IgnorePointer(
                  ignoring: !state.showSave,
                  child: ExcludeSemantics(
                    excluding: !state.showSave,
                    child: AnimatedSlide(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      offset: state.showSave ? Offset.zero : const Offset(0, 1),
                      child: ColoredBox(
                        color: theme.workoutHeaderSurface,
                        child: Padding(
                          padding: EdgeInsets.only(left: 16, right: 16, top: 14, bottom: insets.bottom + 8),
                          child: UiKitButton.glowing(
                            label: review ? 'Save workout' : 'Save changes',
                            height: 52,
                            onPressed: state.saving ? null : onSave,
                            loading: state.saving,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _group(BuildContext context, WorkoutExerciseGroup g) {
    UiKitActiveExerciseCard card(WorkoutExercise item, String? badge) {
      final e = state.executionFor(item);
      final note = state.note(e), image = item.exercise.imageUrl;
      Future<void> editNote() async {
        final n = await editJournalNote(context, initial: note);
        if (n != null && context.mounted) onNote(e, n);
      }

      return UiKitActiveExerciseCard(
        title: item.exercise.name,
        noteLabel: note.isEmpty ? 'Add a note' : note,
        image: image == null || image.isEmpty ? null : CachedNetworkImageProvider(image),
        badge: badge,
        insideGroup: badge != null,
        onTap: state.saving ? null : editNote,
        onActions: state.saving ? null : editNote,
        log: JournalExerciseLog(state: state, item: item, onChange: onChange),
      );
    }

    final number = g.number;
    if (number == null) return card(g.exercises.single, null);
    final sets = g.exercises.map(state.setsFor).toList();
    final rounds = sets.map((s) => s.length).reduce(math.max);
    final done = List.generate(
      rounds,
      (i) => sets.every((s) => i < s.length && state.values(s[i]).outcome == WorkoutSetOutcome.performed),
    ).where((v) => v).length;
    return UiKitActiveSuperset(
      title: 'Superset $number · $rounds rounds',
      roundsLabel: done < rounds ? '$done / $rounds rounds' : null,
      skippedLabel: done < rounds ? '${rounds - done} skipped' : null,
      exercises: [for (final (i, item) in g.exercises.indexed) card(item, '${supersetLetter(number)}${i + 1}')],
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class JournalMetrics extends StatelessWidget {
  const JournalMetrics({super.key, required this.state});
  final WorkoutJournalDetailsViewState state;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), m = state.metrics;
    return UiKitGradientSurface(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (final (i, metric) in [
                (journalElapsed(state.workout?.duration), 'Time'),
                ('${m.done}/${m.total}', 'Sets'),
                (journalMetricNumber(m.volume), 'kg volume'),
                ('${m.reps}', 'Reps'),
              ].indexed) ...[
                if (i > 0) VerticalDivider(width: 1, color: t.glassDivider),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(metric.$1, style: t.text.stageTitle),
                      ),
                      const SizedBox(height: 2),
                      Text(metric.$2, style: t.text.completionMetricCaption),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
