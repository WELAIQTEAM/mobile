import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_initial_params.dart';

abstract class WorkoutJournalDetailsViewState {
  Workout? get workout;
  Map<String, String> get exerciseNames;
  bool get isLoading;
  bool get hasError;
}

class WorkoutJournalDetailsPresentationViewState implements WorkoutJournalDetailsViewState {
  const WorkoutJournalDetailsPresentationViewState({
    this.workout,
    this.isLoading = true,
    this.hasError = false,
  });

  factory WorkoutJournalDetailsPresentationViewState.initial(
    WorkoutJournalDetailsInitialParams params,
  ) => const WorkoutJournalDetailsPresentationViewState();

  @override
  final Workout? workout;

  @override
  Map<String, String> get exerciseNames => {
    for (final exercise in workout?.exercises ?? []) exercise.id: exercise.name,
  };

  @override
  final bool isLoading;

  @override
  final bool hasError;

  WorkoutJournalDetailsPresentationViewState copyWith({
    Workout? workout,
    bool? isLoading,
    bool? hasError,
  }) => WorkoutJournalDetailsPresentationViewState(
    workout: workout ?? this.workout,
    isLoading: isLoading ?? this.isLoading,
    hasError: hasError ?? this.hasError,
  );
}
