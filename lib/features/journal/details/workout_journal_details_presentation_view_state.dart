import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';

abstract class WorkoutJournalDetailsViewState {
  Workout? get workout;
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
