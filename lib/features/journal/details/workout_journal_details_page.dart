import 'dart:math' as math;
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_sheet_exercise_header.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/journal/details/journal_exercise_log.dart';
import 'package:fitai/uikit/components/exercise/exercise_note_sheet.dart';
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
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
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
    final w = state.workout;
    final review = state.mode == JournalDetailsMode.review;
    final theme = UiKitTheme.of(context);
    final history = state.history;
    final date = w?.startedAt ?? w?.finishedAt ?? w?.scheduledDate ?? history?.startedAt;
    final week = state.programWeek;
    final label = [
      if (review && w != null) w.title,
      if (date != null) journalEditorDate(date, monthFirst: !review),
      if (!review && week != null) 'Week $week',
    ].join(' · ').toUpperCase();
    return PopScope(
      canPop: !state.saving,
      child: UiKitScaffold(
        backgroundColor: WorkoutColors.header,
        appBar: UiKitAppBar(
          onBack: state.saving ? null : onBack,
          toolbarHeight: review
              ? 24 + MediaQuery.textScalerOf(context).scale(46)
              : 22 + MediaQuery.textScalerOf(context).scale(54),
          leadingWidth: 72,
          titleSpacing: 0,
          backButton: UiKitGradientSurface(
            blur: false,
            child: IconButton(
              tooltip: 'Back',
              onPressed: state.saving ? null : onBack,
              icon: review
                  ? Assets.uikit.iconActiveBack.svg(width: 20, height: 20)
                  : const Icon(Icons.chevron_left, size: 21),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            ),
          ),
          backgroundColor: WorkoutColors.header,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: review ? 0 : 8,
            children: [
              Text(
                label,
                style: theme.type.overline.accent,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                review ? 'REVIEW LOG' : (w?.title ?? history?.title ?? 'Workout').toUpperCase(),
                style: theme.type.h2.main,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: [
            if (!review && w != null)
              UiKitGradientSurface(
                blur: false,
                child: IconButton(
                  tooltip: 'Workout actions',
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(44),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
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
          if (w == null && history == null && state.isLoading) return const SizedBox.shrink();
          if (w == null && history == null) {
            return Center(
              child: TextButton(onPressed: onLoad, child: const Text('Retry')),
            );
          }
          final groups = state.groups;
          return Stack(
            children: [
              ListView(
                padding: EdgeInsets.only(
                  top: insets.top + (review ? 4 : 8),
                  left: insets.left + 16,
                  right: insets.right + 16,
                  bottom: insets.bottom + (state.showSave ? 96 : 24),
                ),
                children: [
                  JournalMetrics(state: state),
                  if (w == null && history != null) ...[
                    const SizedBox(height: 20),
                    for (final exercise in history.exercises)
                      ListTile(
                        title: Text(exercise.name ?? 'Exercise'),
                        subtitle: Text('${exercise.sets.length} sets'),
                      ),
                    if (state.hasError) TextButton(onPressed: onLoad, child: const Text('Retry')),
                  ],
                  if (review) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: theme.colors.bgControl,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          Assets.uikit.iconActivePen.svg(
                            width: 16,
                            height: 16,
                            colorFilter: const ColorFilter.mode(WorkoutColors.accent, BlendMode.srcIn),
                          ),
                          Expanded(
                            child: Text(
                              'Tap any number to fix weight or reps. Skipped sets aren’t counted, tick them if you did them.',
                              style: theme.type.caption.main,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  for (var i = 0; i < groups.length; i++) ...[
                    if (i == 0 || groups[i - 1].section != groups[i].section) ...[
                      SizedBox(
                        height: i == 0
                            ? 20
                            : review
                            ? 32
                            : 24,
                      ),
                      Text(
                        groups[i].section == 'Main' ? 'MAIN WORKOUT' : groups[i].section.toUpperCase(),
                        style: theme.type.overline.secondary,
                      ),
                    ],
                    SizedBox(height: i > 0 && groups[i - 1].section == groups[i].section ? 24 : 8),
                    _group(context, groups[i]),
                  ],
                  if (!review && w != null) ...[
                    const SizedBox(height: 28),
                    WorkoutActionButton(
                      label: 'Add exercise',
                      retainAppearanceWhenDisabled: true,
                      secondary: true,
                      blur: false,
                      onPressed: null,
                      leading: Assets.uikit.iconActivePlus.svg(width: 16, height: 16),
                    ),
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
                      child: Padding(
                        padding: EdgeInsets.only(left: 16, right: 16, top: 14, bottom: insets.bottom + 8),
                        child: WorkoutActionButton(
                          label: review ? 'Save workout' : 'Save changes',
                          onPressed: state.saving ? null : onSave,
                          loading: state.saving,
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
        final n = await editJournalNote(
          context,
          initial: note,
          label: badge == null ? item.exercise.name : 'Superset ${g.number} · $badge',
          image: image == null || image.isEmpty ? null : CachedNetworkImageProvider(image),
        );
        if (n != null && context.mounted) onNote(e, n);
      }

      return UiKitActiveExerciseCard(
        title: item.exercise.name,
        note: note,
        onNote: state.saving ? null : editNote,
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
      showTitleWithCount: true,
      roundsLabel: done < rounds ? '$done / $rounds rounds' : null,
      skippedLabel: done < rounds ? '${rounds - done} skipped' : null,
      exercises: [for (final (i, item) in g.exercises.indexed) card(item, '${supersetLetter(number)}${i + 1}')],
    );
  }
}

class JournalMetrics extends StatelessWidget {
  const JournalMetrics({super.key, required this.state});
  final WorkoutJournalDetailsViewState state;
  @override
  Widget build(BuildContext context) {
    final m = state.metrics;
    final theme = UiKitTheme.of(context);
    final review = state.mode == JournalDetailsMode.review;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.bgSecondary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: review ? theme.colors.borderMain : WorkoutColors.panelBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (final (i, metric) in [
                (journalElapsed(state.workout?.duration ?? state.history?.duration), 'Time'),
                ('${m.done}/${m.total}', 'Sets'),
                (journalMetricNumber(m.volume), 'kg volume'),
                ('${m.reps}', 'Reps'),
              ].indexed) ...[
                if (i > 0) VerticalDivider(width: 1, color: WorkoutColors.divider),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(metric.$1, style: review ? theme.type.h4.main : WorkoutText.stageTitle),
                      ),
                      const SizedBox(height: 2),
                      Text(metric.$2, style: review ? theme.type.finePrint.secondary : WorkoutText.skippedRounds),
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
