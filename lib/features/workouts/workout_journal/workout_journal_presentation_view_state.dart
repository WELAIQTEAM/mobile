import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_initial_params.dart';

abstract class WorkoutJournalViewState {
  List<WorkoutSummary> get workouts;
  Map<String, Workout> get details;
  bool get isLoading;
  bool get hasError;
}

class WorkoutJournalPresentationViewState implements WorkoutJournalViewState {
  const WorkoutJournalPresentationViewState({
    this.workouts = const [],
    this.details = const {},
    this.isLoading = true,
    this.hasError = false,
  });
  factory WorkoutJournalPresentationViewState.initial(WorkoutJournalInitialParams params) =>
      const WorkoutJournalPresentationViewState();
  @override
  final List<WorkoutSummary> workouts;
  @override
  final Map<String, Workout> details;
  @override
  final bool isLoading;
  @override
  final bool hasError;

  WorkoutJournalPresentationViewState copyWith({
    List<WorkoutSummary>? workouts,
    Map<String, Workout>? details,
    bool? isLoading,
    bool? hasError,
  }) => WorkoutJournalPresentationViewState(
    workouts: workouts ?? this.workouts,
    details: details ?? this.details,
    isLoading: isLoading ?? this.isLoading,
    hasError: hasError ?? this.hasError,
  );
}
