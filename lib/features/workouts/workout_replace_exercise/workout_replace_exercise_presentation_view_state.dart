import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';

abstract class WorkoutReplaceExerciseViewState {
  WorkoutExercise? get exercise;
  List<CatalogExerciseAlternative> get alternatives;
  Map<String, Exercise> get details;
  String? get selectedId;
  bool get isLoading;
  bool get hasError;
  bool get isSaving;
}

class WorkoutReplaceExercisePresentationViewState implements WorkoutReplaceExerciseViewState {
  const WorkoutReplaceExercisePresentationViewState({required this.exercise, this.alternatives = const [],
    this.details = const {}, this.selectedId, this.isLoading = true, this.hasError = false,
    this.saveResult = const FutureResult<void>.empty()});

  factory WorkoutReplaceExercisePresentationViewState.initial(WorkoutReplaceExerciseInitialParams params) =>
      WorkoutReplaceExercisePresentationViewState(exercise: params.exercise);

  @override
  final WorkoutExercise? exercise;
  @override
  final List<CatalogExerciseAlternative> alternatives;
  @override
  final Map<String, Exercise> details;
  @override
  final String? selectedId;
  @override
  final bool isLoading;
  @override
  final bool hasError;
  final FutureResult<void> saveResult;
  @override
  bool get isSaving => saveResult.isPending;

  WorkoutReplaceExercisePresentationViewState copyWith({List<CatalogExerciseAlternative>? alternatives,
    Map<String, Exercise>? details, String? selectedId, bool? isLoading, bool? hasError, FutureResult<void>? saveResult}) =>
      WorkoutReplaceExercisePresentationViewState(exercise: exercise, alternatives: alternatives ?? this.alternatives,
        details: details ?? this.details, selectedId: selectedId ?? this.selectedId, isLoading: isLoading ?? this.isLoading,
        hasError: hasError ?? this.hasError, saveResult: saveResult ?? this.saveResult);
}
