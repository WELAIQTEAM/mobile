import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';

import 'package:fitai/features/workouts/domain/model/workout.dart';

typedef CalendarWorkout = ({Workout? plan, String id, String title, bool done, String summary, List<String> muscles});

abstract class WorkoutJournalViewState {
  DateTime get today;
  DateTime get selectedDate;
  int get weeklyDone;
  String? get programLabel;
  Map<int, List<CalendarWorkout>> get days;
  FutureResult<void> get loadStatus;
}

class WorkoutJournalPresentationViewState implements WorkoutJournalViewState {
  const WorkoutJournalPresentationViewState({
    required this.today,
    required this.selectedDate,
    this.programLabel,
    this.days = const {},
    this.weeklyDone = 0,
    this.loadStatus = const FutureResult.empty(),
  });

  factory WorkoutJournalPresentationViewState.initial(WorkoutJournalInitialParams params) {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final program = params.program;
    return WorkoutJournalPresentationViewState(
      today: day,
      selectedDate: params.date ?? day,
      programLabel: program == null
          ? null
          : [
              program.title,
              if (program.currentWeek case final week?) 'Week $week of ${program.durationWeeks}',
            ].join(' · '),
    );
  }

  @override
  final String? programLabel;
  @override
  final DateTime today;
  @override
  final DateTime selectedDate;
  @override
  final int weeklyDone;
  @override
  final Map<int, List<CalendarWorkout>> days;
  @override
  final FutureResult<void> loadStatus;

  WorkoutJournalPresentationViewState copyWith({
    DateTime? today,
    DateTime? selectedDate,
    int? weeklyDone,
    Map<int, List<CalendarWorkout>>? days,
    FutureResult<void>? loadStatus,
  }) => WorkoutJournalPresentationViewState(
    programLabel: programLabel,
    today: today ?? this.today,
    selectedDate: selectedDate ?? this.selectedDate,
    weeklyDone: weeklyDone ?? this.weeklyDone,
    days: days ?? this.days,
    loadStatus: loadStatus ?? this.loadStatus,
  );
}
