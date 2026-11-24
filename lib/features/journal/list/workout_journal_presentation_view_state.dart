import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';

abstract class WorkoutJournalViewState {
  List<WorkoutHistory> get workouts;
  FutureResult<void> get loadStatus;
  int get personalRecords;
  bool get hasError;
  DateTime get today;
  DateTime get selectedDate;
}

class WorkoutJournalPresentationViewState implements WorkoutJournalViewState {
  WorkoutJournalPresentationViewState({
    DateTime? today,
    this.workouts = const [],
    this.personalRecords = 0,
    this.loadStatus = const FutureResult.empty(),
    this.hasError = false,
    required this.selectedDate,
  }) : today = today ?? DateTime.now();

  factory WorkoutJournalPresentationViewState.initial(WorkoutJournalInitialParams params) =>
      WorkoutJournalPresentationViewState(selectedDate: DateTime.now());

  @override
  final List<WorkoutHistory> workouts;
  @override
  final FutureResult<void> loadStatus;
  @override
  final int personalRecords;
  @override
  final bool hasError;
  @override
  final DateTime today;
  @override
  final DateTime selectedDate;

  WorkoutJournalPresentationViewState copyWith({
    List<WorkoutHistory>? workouts,
    FutureResult<void>? loadStatus,
    int? personalRecords,
    bool? hasError,
    DateTime? today,
    DateTime? selectedDate,
  }) => WorkoutJournalPresentationViewState(
    workouts: workouts ?? this.workouts,
    personalRecords: personalRecords ?? this.personalRecords,
    loadStatus: loadStatus ?? this.loadStatus,
    hasError: hasError ?? this.hasError,
    today: today ?? this.today,
    selectedDate: selectedDate ?? this.selectedDate,
  );
}
