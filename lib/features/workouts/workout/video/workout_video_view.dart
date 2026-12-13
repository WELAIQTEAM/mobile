import 'package:fitai/features/workouts/workout/workout_back_scope.dart';
import 'package:fitai/features/workouts/workout/workout_elapsed_time.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_view.dart';
import 'package:fitai/features/workouts/workout/video/current_exercise_journal.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/workouts/workout/video/workout_journal_panel.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_progress.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_details.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_stage.dart';
import 'package:fitai/features/workouts/workout/video/workout_technique.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WorkoutVideoView extends StatefulWidget {
  const WorkoutVideoView({super.key, required this.viewModel, required this.setsForExercise});

  final WorkoutViewModel viewModel;
  final ExerciseSetsViewModel Function(String) setsForExercise;

  @override
  State<WorkoutVideoView> createState() => _WorkoutVideoViewState();
}

class _WorkoutVideoViewState extends State<WorkoutVideoView> {
  bool _technique = false;
  bool _journalOpen = false;
  late final PageController _pageController;
  WorkoutViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: viewModel.state.exerciseIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<WorkoutViewModel, WorkoutViewState>(
    bloc: viewModel,
    buildWhen: (previous, next) {
      if (workoutContentChanged(previous, next)) return true;
      if (identical(previous.exerciseHistory, next.exerciseHistory)) return false;
      final id = next.exercises.elementAtOrNull(next.exerciseIndex)?.exercise.id;
      return previous.exerciseHistory[id] != next.exerciseHistory[id];
    },
    listenWhen: (previous, next) =>
        (previous.phase != next.phase || previous.canRetryFinish != next.canRetryFinish) &&
        (next.phase == WorkoutPhase.rest || next.canRetryFinish),
    listener: (_, _) => _journalOpen = false,
    builder: (context, state) {
      final resting = state.phase == WorkoutPhase.rest;
      final next = resting ? viewModel.nextAfterRest : null;
      final item = state.exercises.elementAtOrNull(state.exerciseIndex);
      final technique = _technique && item != null && !resting && !state.canRetryFinish;
      final outcomes = state.listSetOutcomes;
      final progress = state.progressForList(outcomes);
      final set = item?.planned.sessionSets.elementAtOrNull(state.setNumber - 1);
      final group = groupWorkoutExercises(
        state.exercises,
      ).where((g) => state.exerciseIndex >= g.start && state.exerciseIndex < g.start + g.exercises.length).firstOrNull;
      final details = state.videoDetails(group);
      final number = group?.number;
      final offset = state.exerciseIndex - (group?.start ?? 0);
      final groupLabel = number == null ? null : 'Superset $number · ${supersetLetter(number)}${offset + 1}';
      final playVideo = !resting && !state.canRetryFinish && !_journalOpen && (ModalRoute.isCurrentOf(context) ?? true);
      final stage = WorkoutVideoStage(
        technique: technique,
        freezeBackdrop: _journalOpen && !resting && !state.canRetryFinish,
        rest: resting || state.canRetryFinish
            ? WorkoutRestView(
                clock: BlocSelector<WorkoutViewModel, WorkoutViewState, (int, int)>(
                  bloc: viewModel,
                  selector: (state) => (state.seconds, state.restDuration),
                  builder: (_, time) => WorkoutRestClock(seconds: time.$1, duration: time.$2),
                ),
                next: state.canRetryFinish ? null : viewModel.restNext,
                retry: state.canRetryFinish,
                onAdjust: state.isBusy || state.canRetryFinish ? null : viewModel.adjustRestTime,
                onSkip: state.isBusy
                    ? null
                    : state.canRetryFinish
                    ? viewModel.retryFinish
                    : viewModel.startNextSet,
              )
            : null,
        journalBuilder: (insets, dock) => NotificationListener<DraggableScrollableNotification>(
          onNotification: (notification) {
            final open = notification.extent > notification.minExtent;
            if (_journalOpen != open) setState(() => _journalOpen = open);
            return false;
          },
          child: technique
              ? TechniquePanel(exercise: item.exercise, insets: insets, dock: dock, onBack: viewModel.showWorkoutList)
              : WorkoutJournalPanel(
                  onBack: viewModel.showWorkoutList,
                  insets: insets,
                  dock: dock,
                  headerBuilder: (close) => WorkoutJournalHeader(
                    onMore: state.isBusy || item == null
                        ? null
                        : () => viewModel.showJournalExerciseActions(state.exerciseIndex, groupLabel),
                    done: progress.done,
                    total: progress.total,
                    onClose: close,
                  ),
                  content: item == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: EdgeInsets.only(left: insets.left + 16, right: insets.right + 16),
                          child: CurrentExerciseJournal(
                            key: ValueKey(item.planned.id),
                            state: state,
                            exercise: item,
                            model: widget.setsForExercise(item.planned.id),
                            upcomingSetIndex: next?.exerciseIndex == state.exerciseIndex ? next?.setIndex : null,
                            groupLabel: groupLabel,
                            nextHint: number != null && offset + 1 < group!.exercises.length
                                ? 'Next: ${supersetLetter(number)}${offset + 2} ${group.exercises[offset + 1].exercise.name} — no rest inside a superset'
                                : null,
                            onRest: () => viewModel.chooseRestDuration(state.exerciseIndex),
                            onNote: () => viewModel.editJournalExerciseNote(state.exerciseIndex, groupLabel),
                          ),
                        ),
                ),
        ),
        header: WorkoutVideoHeader(
          spacing: resting ? 12 : 8,
          elapsed: WorkoutElapsedTime(viewModel: viewModel, padMinutes: false),
          done: progress.done,
          total: progress.total,
          segments: progress.segments,
          currentIndex: resting ? group?.start ?? state.exerciseIndex : state.exerciseIndex,
          onBack: viewModel.showWorkoutList,
          onFinish: state.isBusy ? null : viewModel.finishFromMenu,
          onMore: state.isBusy || item == null ? null : viewModel.showWorkoutSettings,
        ),
        title: WorkoutVideoTitle(caption: details.caption, title: state.exerciseName, chips: details.chips),
        mode: WorkoutVideoModeSelector(
          technique: technique,
          onSelect: item == null || resting || state.canRetryFinish
              ? null
              : (value) => setState(() => _technique = value),
        ),
        dock: technique
            ? const TechniqueDock()
            : item == null || set == null
            ? WorkoutVideoDock(summary: details.summary, logLabel: details.logLabel)
            : Builder(
                builder: (context) {
                  final model = widget.setsForExercise(item.planned.id);
                  final target = PlannedWorkoutSetInputTarget(item.planned.id, set.id);
                  return BlocSelector<ExerciseSetsViewModel, ExerciseSetsViewState, bool>(
                    bloc: model,
                    selector: (s) => s.isLogging(target),
                    builder: (context, loading) => WorkoutVideoDock(
                      summary: details.summary,
                      logLabel: details.logLabel,
                      loading: loading,
                      onLog:
                          loading ||
                              resting ||
                              state.isBusy ||
                              state.canRetryFinish ||
                              state.showsRecordedSet ||
                              outcomes.containsKey(set.id)
                          ? null
                          : () => model.logSet(state.setNumber - 1),
                    ),
                  );
                },
              ),
        video: BlocListener<WorkoutViewModel, WorkoutViewState>(
          bloc: viewModel,
          listenWhen: (previous, current) =>
              previous.exerciseIndex != current.exerciseIndex ||
              previous.exercises.elementAtOrNull(previous.exerciseIndex)?.planned.id !=
                  current.exercises.elementAtOrNull(current.exerciseIndex)?.planned.id ||
              previous.exercises.elementAtOrNull(previous.exerciseIndex)?.exercise.id !=
                  current.exercises.elementAtOrNull(current.exerciseIndex)?.exercise.id,
          listener: (context, state) {
            if (_technique) {
              setState(() {
                _technique = false;
                _journalOpen = false;
              });
            }
            if (_pageController.hasClients && _pageController.page?.round() != state.exerciseIndex) {
              _pageController.jumpToPage(state.exerciseIndex);
            }
          },
          child: PageView.builder(
            controller: _pageController,
            physics: state.isBusy ? const NeverScrollableScrollPhysics() : null,
            allowImplicitScrolling: true,
            itemCount: state.exercises.length,
            onPageChanged: viewModel.selectExercise,
            findChildIndexCallback: (key) {
              if (key is! ValueKey<String>) return null;
              final index = state.exercises.indexWhere((item) => item.planned.id == key.value);
              return index < 0 ? null : index;
            },
            itemBuilder: (context, index) => ExerciseVideo(
              technique: technique && index == state.exerciseIndex,
              imageUrl: state.exercises[index].exercise.imageUrl,
              key: ValueKey(state.exercises[index].planned.id),
              videoUrl: state.exercises[index].exercise.videoUrl,
              autoplay: true,
              soundEnabled: state.soundEnabled,
              isActive: index == state.exerciseIndex,
              isPlaying: index == state.exerciseIndex && playVideo && !technique,
              background: true,
            ),
          ),
        ),
      );
      // During rest there is no journal panel to handle the route's back gesture.
      return resting || state.canRetryFinish
          ? WorkoutBackScope(onBack: viewModel.showWorkoutList, child: stage)
          : stage;
    },
  );
}
