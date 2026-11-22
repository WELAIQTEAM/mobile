import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_view.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_view.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutPage extends StatefulWidget with HasInitialParams {
  const WorkoutPage({super.key, required this.initialParams});
  @override
  final WorkoutInitialParams initialParams;
  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage>
    with ViewModelStateMixinAuto<WorkoutViewState, WorkoutViewModel, WorkoutPage> {
  final _setsModels = <String, ExerciseSetsViewModel>{};

  ExerciseSetsViewModel _setsForExercise(String id) => _setsModels.putIfAbsent(
    id,
    () => getIt<ExerciseSetsViewModel>(param1: id, param2: viewModel)..initialize(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) getIt<ExerciseVideoWarmup>().clear();
    });
  }

  @override
  void dispose() {
    for (final model in _setsModels.values) {
      model.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => stateObserver(
    buildWhen: (previous, current) => previous.showsList != current.showsList,
    builder: (context, state) {
      if (!state.showsList) {
        return WorkoutVideoView(viewModel: viewModel, setsForExercise: _setsForExercise);
      }
      return stateObserver(builder: _buildList);
    },
  );

  Widget _buildList(BuildContext context, WorkoutViewState state) {
    final theme = UiKitTheme.of(context);
    return UiKitScaffold(
      backgroundColor: theme.background,
      appBar: UiKitAppBar(
        backgroundColor: Colors.transparent,
        onBack: viewModel.returnToWorkoutDetails,
        backLabel: 'Вернуться к деталям тренировки',
        backButton: UiKitGlassPanel(
          radius: 20,
          tint: const Color(0x66000000),
          borderColor: const Color(0x73FFFFFF),
          child: InkWell(
            onTap: viewModel.returnToWorkoutDetails,
            child: const SizedBox(width: 40, height: 40, child: Icon(Icons.chevron_left, color: Colors.white)),
          ),
        ),
        actions: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              boxShadow: [BoxShadow(color: theme.accent.withValues(alpha: .4), blurRadius: 18)],
            ),
            child: UiKitButton(
              label: 'FINISH',
              onPressed: state.isBusy ? null : viewModel.finishFromMenu,
              size: UiKitButtonSize.compact,
              width: UiKitButtonWidth.content,
              height: 40,
              borderRadius: 100,
              labelStyle: const TextStyle(
                fontFamily: 'BarlowCondensed',
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: Colors.black,
                letterSpacing: .36,
              ),
            ),
          ),
        ],
      ),
      bodyBuilder: (context, insets) => WorkoutListView(
        state: state,
        viewModel: viewModel,
        onOpenExercise: viewModel.openExerciseVideo,
        setsForExercise: _setsForExercise,
        insets: insets,
      ),
    );
  }
}
