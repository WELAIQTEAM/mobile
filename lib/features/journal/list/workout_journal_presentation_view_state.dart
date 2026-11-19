import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';

abstract class WorkoutJournalViewState {
  List<WorkoutHistory> get workouts;
  FutureResult<void> get loadStatus;
  bool get hasError;
  DateTime get selectedDate;
}

class WorkoutJournalPresentationViewState implements WorkoutJournalViewState {
  const WorkoutJournalPresentationViewState({
    this.workouts = const [],
    this.loadStatus = const FutureResult.empty(),
    this.hasError = false,
    required this.selectedDate,
  });

  factory WorkoutJournalPresentationViewState.initial(WorkoutJournalInitialParams params) =>
      WorkoutJournalPresentationViewState(selectedDate: DateTime.now());

  @override
  final List<WorkoutHistory> workouts;
  @override
  final FutureResult<void> loadStatus;
  @override
  final bool hasError;
  @override
  final DateTime selectedDate;

  WorkoutJournalPresentationViewState copyWith({
    List<WorkoutHistory>? workouts,
    FutureResult<void>? loadStatus,
    bool? hasError,
    DateTime? selectedDate,
  }) => WorkoutJournalPresentationViewState(
    workouts: workouts ?? this.workouts,
    loadStatus: loadStatus ?? this.loadStatus,
    hasError: hasError ?? this.hasError,
    selectedDate: selectedDate ?? this.selectedDate,
  );
}
