import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';

abstract class RestDurationViewState {
  String get exerciseName;
  Duration get selectedDuration;
}

class RestDurationPresentationViewState implements RestDurationViewState {
  const RestDurationPresentationViewState({required this.exerciseName, required this.selectedDuration});

  factory RestDurationPresentationViewState.initial(RestDurationInitialParams params) =>
      RestDurationPresentationViewState(exerciseName: params.exerciseName, selectedDuration: params.initialDuration);

  @override
  final String exerciseName;
  @override
  final Duration selectedDuration;

  RestDurationPresentationViewState copyWith({Duration? selectedDuration}) => RestDurationPresentationViewState(
    exerciseName: exerciseName,
    selectedDuration: selectedDuration ?? this.selectedDuration,
  );
}
