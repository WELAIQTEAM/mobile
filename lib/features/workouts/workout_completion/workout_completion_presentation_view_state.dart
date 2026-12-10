import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/journal/list/workout_journal_format.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';

typedef CompletionMuscle = ({int id, String name, double fraction});
typedef CompletionBest = ({String title, String detail});

abstract interface class WorkoutCompletionViewState {
  List<({String title, String detail})> get logRows;
  int get done;
  int get total;
  int get reps;
  num get volume;
  String get time;
  String get subtitle;
  String get eyebrow;
  List<CompletionMuscle> get muscles;
  List<CompletionBest> get bests;
  bool get canSave;
  bool get saving;
  bool get countInStats;
}

class WorkoutCompletionPresentationViewState implements WorkoutCompletionViewState {
  WorkoutCompletionPresentationViewState._(
    this.params,
    this.end,
    this.muscles,
    this.bests,
    this.saveStatus,
    this.countInStats,
  );
  factory WorkoutCompletionPresentationViewState.initial(WorkoutCompletionInitialParams params) =>
      WorkoutCompletionPresentationViewState._(
        params,
        params.workout?.finishedAt ?? params.endedAt ?? DateTime.now(),
        const [],
        const [],
        const FutureResult.empty(),
        true,
      );
  final WorkoutCompletionInitialParams params;
  final DateTime end;
  @override
  final List<CompletionMuscle> muscles;
  @override
  final List<CompletionBest> bests;
  final FutureResult<void> saveStatus;
  @override
  final bool countInStats;
  @override
  bool get saving => saveStatus.isPending;
  @override
  bool get canSave => params.workout != null && !saving;
  @override
  late final List<({String title, String detail})> logRows = _logRows();

  List<({String title, String detail})> _logRows() {
    final workout = params.workout;
    if (workout == null) return [];
    final names = {for (final e in workout.exercises) e.id: e.name};
    return workout.plan
        .map((plan) {
          final executions = workout.executions.where((e) => e.plannedExerciseId == plan.id);
          final sets = executions.expand((e) => e.sets).where((s) => s.outcome == WorkoutSetOutcome.performed).toList();
          final first = sets.firstOrNull;
          final count = plan.sessionSets.length;
          var detail = '${sets.length} of $count sets';
          if (first != null && sets.length >= count) {
            final same = sets.every((s) => s.weightKg == first.weightKg && s.repetitions == first.repetitions);
            detail = same && first.repetitions != null
                ? '${sets.length} × ${first.repetitions}${first.weightKg == null ? '' : ' · ${journalMetricNumber(first.weightKg!)} kg'}'
                : '${sets.length} sets';
          }
          return (
            title: names[executions.lastOrNull?.actualExerciseId] ?? names[plan.exerciseId] ?? 'Exercise',
            detail: detail,
          );
        })
        .toList(growable: false);
  }

  @override
  int get done => params.workout == null ? 0 : journalSetCount(params.workout!);
  @override
  int get total {
    final workout = params.workout;
    if (workout == null) return 0;
    final ids = {
      for (final e in workout.plan)
        for (final s in e.sessionSets) s.id,
    };
    final logged = {
      for (final e in workout.executions)
        for (final s in e.sets)
          if (s.plannedSetId != null) s.plannedSetId!,
    };
    final extras = workout.executions.expand((e) => e.sets).where((s) => s.plannedSetId == null).length;
    return {...ids, ...logged}.length + extras;
  }

  @override
  num get volume => params.workout == null ? 0 : journalVolume(params.workout!);
  @override
  int get reps =>
      params.workout?.executions
          .expand((e) => e.sets)
          .where((s) => s.outcome == WorkoutSetOutcome.performed)
          .fold<int>(0, (v, s) => v + (s.repetitions ?? 0)) ??
      0;
  @override
  String get time {
    final start = params.workout?.startedAt;
    if (start == null || start.isAfter(end)) return '—';
    final seconds = end.difference(start).inSeconds;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  String get subtitle => params.workout?.title ?? '';
  @override
  String get eyebrow {
    final workout = params.workout;
    if (workout == null) return '';
    final d = (workout.startedAt ?? workout.scheduledDate ?? end).toLocal();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${weekdays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';
  }

  WorkoutCompletionPresentationViewState copyWith({
    WorkoutCompletionInitialParams? params,
    List<CompletionMuscle>? muscles,
    List<CompletionBest>? bests,
    FutureResult<void>? saveStatus,
    bool? countInStats,
  }) => WorkoutCompletionPresentationViewState._(
    params ?? this.params,
    end,
    muscles ?? this.muscles,
    bests ?? this.bests,
    saveStatus ?? this.saveStatus,
    countInStats ?? this.countInStats,
  );
}
