import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_view_model.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_presentation_view_state.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_navigator.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_page.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'active_workout_scene.dart';

class _Navigator extends Fake implements ExerciseViewerNavigator {}

Future<Widget> techniqueScene(Map<String, ImageProvider> photos) async {
  final (_, items) = await buildWorkoutSceneData(photos, video: true, videoOverview: true);
  final source = items[1].exercise;
  final selected = WorkoutExercise(
    items[1].planned,
    Exercise(
      id: source.id,
      name: source.name,
      measurementType: source.measurementType,
      categoryId: source.categoryId,
      muscles: source.muscles,
      imageUrl: source.imageUrl,
      videoUrl: source.videoUrl,
      instructionText:
          '1. Hinge at the hips, not a squat\n2. Keep the weights close to your legs\n3. Neutral spine, chest proud',
      warning:
          'Rounding the back\nBrace your core before each rep\n\nBending the knees too much\nSoft knees, shins stay vertical\n\nGoing too low\nStop at the hamstring stretch',
    ),
  );
  final group = groupWorkoutExercises([selected, items[2]]).single;
  getIt.registerFactoryParam<ExerciseViewerViewModel, ExerciseViewerInitialParams, dynamic>(
    (params, _) => ExerciseViewerViewModel(ExerciseViewerPresentationViewState.initial(params), params, _Navigator()),
  );
  addTearDown(() => getIt.unregister<ExerciseViewerViewModel>());
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: const EdgeInsets.only(top: 44, bottom: 34),
        viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
      ),
      child: Theme(
        data: fitTheme(),
        child: ExerciseViewerPage(
          initialParams: ExerciseViewerInitialParams(item: selected, group: group, setIndex: 1),
        ),
      ),
    ),
  );
}

Future<void> tapTechniqueControl(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).hitTestable());
  await tester.pumpAndSettle();
}
