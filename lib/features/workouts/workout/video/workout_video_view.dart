import 'package:fitai/features/workouts/workout/video/workout_rest_view.dart';
import 'package:fitai/features/workouts/workout/list/workout_exercise_groups.dart';
import 'package:fitai/features/workouts/workout/video/workout_journal_panel.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_progress.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_details.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_stage.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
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
  Widget build(BuildContext context) => BlocBuilder<WorkoutViewModel, WorkoutViewState>(
    bloc: viewModel,
    builder: (context, state) {
      final resting = state.phase == WorkoutPhase.rest;
      final item = state.exercises.elementAtOrNull(state.exerciseIndex);
      final instruction = item?.exercise.instructionText?.trim() ?? '';
      final technique = _technique && instruction.isNotEmpty;
      final details = state.videoDetails;
      final outcomes = state.listSetOutcomes;
      final progress = state.progressForList(outcomes);
      final set = item?.planned.sessionSets.elementAtOrNull(state.setNumber - 1);
      return WorkoutVideoStage(
        rest: resting || state.canRetryFinish
            ? WorkoutRestView(
                seconds: state.seconds,
                duration: state.restDuration,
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
        journalBuilder: (insets, dock) => WorkoutJournalPanel(
          insets: insets,
          dock: dock,
          headerBuilder: (close) => WorkoutJournalHeader(
            title: state.workoutTitle,
            elapsed: progress.elapsed,
            done: progress.done,
            total: progress.total,
            onClose: close,
          ),
          groupsBuilder: (close) => WorkoutExerciseGroups(
            state: state,
            viewModel: viewModel,
            setsForExercise: widget.setsForExercise,
            insets: insets,
            journal: true,
            onOpenExercise: (index) {
              viewModel.selectExercise(index);
              close();
            },
          ),
        ),

        header: WorkoutVideoHeader(
          spacing: resting ? 12 : 8,
          elapsed: progress.elapsed,
          done: progress.done,
          total: progress.total,
          segments: progress.segments,
          onBack: viewModel.showWorkoutList,
          onFinish: state.isBusy ? null : viewModel.finishFromMenu,
          onMore: state.isBusy || item == null ? null : viewModel.showWorkoutSettings,
        ),
        title: WorkoutVideoTitle(caption: details.caption, title: state.exerciseName, chips: details.chips),
        mode: WorkoutVideoModeSelector(
          technique: technique,
          onSelect: instruction.isEmpty || resting || state.canRetryFinish
              ? null
              : (value) => setState(() => _technique = value),
        ),
        dock: item == null || set == null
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
          listenWhen: (previous, current) => previous.exerciseIndex != current.exerciseIndex,
          listener: (context, state) {
            if (_technique) setState(() => _technique = false);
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
              key: ValueKey(state.exercises[index].planned.id),
              videoUrl: state.exercises[index].exercise.videoUrl,
              autoplay: true,
              soundEnabled: state.soundEnabled,
              isActive: index == state.exerciseIndex,
              isPlaying: index == state.exerciseIndex && !resting,
              background: true,
            ),
          ),
        ),
        overlays: [
          if (technique && !resting && !state.canRetryFinish)
            Align(
              alignment: Alignment.center,
              child: FractionallySizedBox(
                widthFactor: .9,
                child: Card(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .28),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        instruction,
                        style: WorkoutText.programDescription.copyWith(color: WorkoutColors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
