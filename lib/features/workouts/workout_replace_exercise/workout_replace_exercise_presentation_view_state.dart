import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';

abstract class WorkoutReplaceExerciseViewState {
  WorkoutExercise? get exercise;
  List<CatalogExerciseAlternative> get alternatives;
  String? get groupLabel;
  String get query;
  bool get useInFutureWorkouts;
  String? get selectedId;
  bool get isLoading;
  bool get hasError;
  bool get isSaving;
}

class WorkoutReplaceExercisePresentationViewState implements WorkoutReplaceExerciseViewState {
  const WorkoutReplaceExercisePresentationViewState({
    required this.exercise,
    this.groupLabel,
    this.alternatives = const [],
    this.query = '',
    this.useInFutureWorkouts = false,
    this.selectedId,
    this.isLoading = true,
    this.hasError = false,
    this.saveResult = const FutureResult<void>.empty(),
  });
  factory WorkoutReplaceExercisePresentationViewState.initial(WorkoutReplaceExerciseInitialParams params) =>
      WorkoutReplaceExercisePresentationViewState(
        exercise: params.exercise,
        groupLabel: params.groupLabel,
        useInFutureWorkouts: params.template?.futureRows.contains(params.exercise?.planned.id) ?? false,
      );
  @override
  final WorkoutExercise? exercise;
  @override
  final String? groupLabel;
  @override
  final List<CatalogExerciseAlternative> alternatives;
  @override
  final String query;
  @override
  final bool useInFutureWorkouts;
  @override
  final String? selectedId;
  @override
  final bool isLoading;
  @override
  final bool hasError;
  final FutureResult<void> saveResult;
  @override
  bool get isSaving => saveResult.isPending;
  WorkoutReplaceExercisePresentationViewState copyWith({
    List<CatalogExerciseAlternative>? alternatives,
    String? query,
    bool? useInFutureWorkouts,
    String? selectedId,
    bool clearSelection = false,
    bool? isLoading,
    bool? hasError,
    FutureResult<void>? saveResult,
  }) => WorkoutReplaceExercisePresentationViewState(
    exercise: exercise,
    groupLabel: groupLabel,
    alternatives: alternatives ?? this.alternatives,
    query: query ?? this.query,
    useInFutureWorkouts: useInFutureWorkouts ?? this.useInFutureWorkouts,
    selectedId: clearSelection ? null : selectedId ?? this.selectedId,
    isLoading: isLoading ?? this.isLoading,
    hasError: hasError ?? this.hasError,
    saveResult: saveResult ?? this.saveResult,
  );
}
