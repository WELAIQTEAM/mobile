import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_presentation_view_state.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_view_model.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_stage.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/features/workouts/workout/video/workout_technique.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';

class ExerciseViewerPage extends StatefulWidget with HasInitialParams {
  const ExerciseViewerPage({super.key, required this.initialParams});
  @override
  final ExerciseViewerInitialParams initialParams;
  @override
  State<ExerciseViewerPage> createState() => _ExerciseViewerPageState();
}

class _ExerciseViewerPageState extends State<ExerciseViewerPage>
    with ViewModelStateMixinAuto<ExerciseViewerViewState, ExerciseViewerViewModel, ExerciseViewerPage> {
  double _drag = 0;
  bool _open = false;
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) {
      final theme = UiKitTheme.of(context);
      final exercise = state.exercise;
      final technique = state.technique;
      return GestureDetector(
        onHorizontalDragStart: (_) => _drag = 0,
        onHorizontalDragUpdate: (event) => _drag += event.primaryDelta!,
        onHorizontalDragEnd: (event) {
          if (_open || exercise == null) return;
          final velocity = event.primaryVelocity ?? 0;
          if (velocity.abs() >= 400 || _drag.abs() > 48) {
            viewModel.selectMode((velocity.abs() >= 400 ? velocity : _drag) < 0);
          }
        },
        child: WorkoutVideoStage(
          preview: true,
          technique: technique,
          freezeBackdrop: _open,
          header: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: UiKitAppBar(
              toolbarHeight: 44,
              leadingWidth: 76,
              clipBehavior: Clip.none,
              onBack: viewModel.navigateBack,
              backButton: videoHeaderControl(
                Assets.uikit.iconActiveBack.svg(width: 20, height: 20),
                'Back to exercises',
                viewModel.navigateBack,
              ),
              actions: [
                if (exercise != null)
                  videoHeaderControl(
                    Assets.uikit.iconExerciseMore.svg(
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(theme.colors.textMain, BlendMode.srcIn),
                    ),
                    'Exercise actions',
                    viewModel.showActions,
                  ),
              ],
            ),
          ),
          title: WorkoutVideoTitle(
            caption: state.caption,
            title: exercise?.name ?? 'Exercise unavailable',
            chips: state.chips,
          ),
          mode: WorkoutVideoModeSelector(
            technique: technique,
            onSelect: exercise == null ? null : viewModel.selectMode,
          ),
          video: ExerciseVideo(
            videoUrl: exercise?.videoUrl,
            imageUrl: exercise?.imageUrl,
            autoplay: true,
            background: true,
            technique: technique,
            isPlaying: !technique && (ModalRoute.isCurrentOf(context) ?? true),
          ),
          dock: const TechniqueDock(),
          journalBuilder: !technique || exercise == null
              ? null
              : (insets, dock) => NotificationListener<DraggableScrollableNotification>(
                  onNotification: (event) {
                    final open = event.extent > event.minExtent;
                    if (_open != open) setState(() => _open = open);
                    return false;
                  },
                  child: TechniquePanel(exercise: exercise, insets: insets, dock: dock, onBack: viewModel.navigateBack),
                ),
        ),
      );
    },
  );
}
