import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_initial_params.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_page.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_presentation_view_state.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_view_model.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_navigator.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_page.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_presentation_view_state.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_view_model.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_page.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../test/uikit/scenes/active_workout_scene.dart';

class _Onboarding extends AppCubit<OnboardingViewState> implements OnboardingViewModel {
  _Onboarding() : super(OnboardingPresentationViewState.initial(const OnboardingInitialParams()));
  @override
  void onNext() => emit((state as OnboardingPresentationViewState).copyWith(step: 1));
  @override
  void onBack() => emit((state as OnboardingPresentationViewState).copyWith(step: 0));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Replacement extends AppCubit<WorkoutReplaceExerciseViewState> implements WorkoutReplaceExerciseViewModel {
  _Replacement(super.initialState);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RestNavigator extends Fake implements RestDurationNavigator {}

Widget onboardingProfileScene() {
  getIt.pushNewScope();
  addTearDown(getIt.popScope);
  getIt.registerFactoryParam<OnboardingViewModel, OnboardingInitialParams, dynamic>((_, _) => _Onboarding());
  return const OnboardingPage(initialParams: OnboardingInitialParams());
}

Widget restProfileScene() {
  getIt.pushNewScope();
  addTearDown(getIt.popScope);
  const params = RestDurationInitialParams(exerciseName: 'Romanian deadlift', initialDuration: Duration(seconds: 90));
  getIt.registerFactoryParam<RestDurationViewModel, RestDurationInitialParams, dynamic>(
    (p, _) => RestDurationViewModel(RestDurationPresentationViewState.initial(p), _RestNavigator()),
  );
  return const Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      child: RestDurationPage(initialParams: params),
    ),
  );
}

Future<Widget> replacementProfileScene(Map<String, ImageProvider> photos) async {
  final (workout, exercises) = await buildWorkoutSceneData(photos);
  final params = WorkoutReplaceExerciseInitialParams(workoutId: workout.id, exercise: exercises[1]);
  final state = WorkoutReplaceExercisePresentationViewState(
    exercise: params.exercise,
    isLoading: false,
    alternatives: [
      for (final entry in exercises.indexed)
        if (entry.$1 != 1)
          CatalogExerciseAlternative(
            id: entry.$2.exercise.id,
            name: entry.$2.exercise.name,
            measurementType: entry.$2.exercise.measurementType,
            position: entry.$1,
          ),
    ],
    details: {for (final item in exercises) item.exercise.id: item.exercise},
  );
  getIt.pushNewScope();
  addTearDown(getIt.popScope);
  getIt.registerFactoryParam<WorkoutReplaceExerciseViewModel, WorkoutReplaceExerciseInitialParams, dynamic>(
    (_, _) => _Replacement(state),
  );
  return Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      child: WorkoutReplaceExercisePage(initialParams: params),
    ),
  );
}
