import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_history_chart.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';

abstract class ExerciseProgressViewState {
  String get muscleLabel;
  Map<String, int> get skippedByWorkout;
  ExerciseHistorySeries? get series;
  int? get estimatedMaxKg;
  List<List<ProgressSet>> get sessions;
  String get exerciseName;
  ExerciseProgressDetails? get details;
  List<ProgressSet> get sets;
  FutureResult<void> get detailsStatus;
  FutureResult<void> get setsStatus;
  bool get detailsError;
  bool get setsError;
  bool get hasMore;
}

class ExerciseProgressPresentationViewState implements ExerciseProgressViewState {
  ExerciseProgressPresentationViewState({
    required this.exerciseName,
    this.details,
    this.muscleLabel = '',
    this.skippedByWorkout = const {},
    this.sets = const [],
    this.detailsStatus = const FutureResult.empty(),
    this.setsStatus = const FutureResult.empty(),
    this.detailsError = false,
    this.setsError = false,
    this.hasMore = false,
  });
  factory ExerciseProgressPresentationViewState.initial(ExerciseProgressInitialParams params) =>
      ExerciseProgressPresentationViewState(exerciseName: params.exerciseName);
  @override
  final String muscleLabel;
  @override
  final Map<String, int> skippedByWorkout;
  @override
  late final ExerciseHistorySeries? series = details == null
      ? null
      : ExerciseHistorySeries(
          details!.exercise,
          sets,
          complete: !hasMore && (sets.isNotEmpty || setsStatus.isFulfilled && !setsError),
        );

  @override
  int? get estimatedMaxKg {
    final best = details?.personalBest, kg = best?.weightKg, reps = best?.reps;
    if (kg == null || kg <= 0 || reps == null || reps <= 0) return null;
    return (reps == 1 ? kg : kg * (1 + reps / 30)).round();
  }

  @override
  late final List<List<ProgressSet>> sessions = _groupSets();
  List<List<ProgressSet>> _groupSets() {
    final groups = <String, List<ProgressSet>>{};
    for (final s in sets) {
      (groups[s.workoutId] ??= []).add(s);
    }
    for (final group in groups.values) {
      group.sort((a, b) {
        final position = a.exercisePosition.compareTo(b.exercisePosition);
        return position != 0 ? position : a.setPosition.compareTo(b.setPosition);
      });
    }
    return groups.values.toList()..sort((a, b) => b.first.workoutStartedAtMs.compareTo(a.first.workoutStartedAtMs));
  }

  @override
  final String exerciseName;
  @override
  final ExerciseProgressDetails? details;
  @override
  final List<ProgressSet> sets;
  @override
  final FutureResult<void> detailsStatus;
  @override
  final FutureResult<void> setsStatus;
  @override
  final bool detailsError;
  @override
  final bool setsError;
  @override
  final bool hasMore;
  ExerciseProgressPresentationViewState copyWith({
    ExerciseProgressDetails? details,
    String? muscleLabel,
    Map<String, int>? skippedByWorkout,
    List<ProgressSet>? sets,
    FutureResult<void>? detailsStatus,
    FutureResult<void>? setsStatus,
    bool? detailsError,
    bool? setsError,
    bool? hasMore,
  }) => ExerciseProgressPresentationViewState(
    exerciseName: exerciseName,
    muscleLabel: muscleLabel ?? this.muscleLabel,
    skippedByWorkout: skippedByWorkout ?? this.skippedByWorkout,
    details: details ?? this.details,
    sets: sets ?? this.sets,
    detailsStatus: detailsStatus ?? this.detailsStatus,
    setsStatus: setsStatus ?? this.setsStatus,
    detailsError: detailsError ?? this.detailsError,
    setsError: setsError ?? this.setsError,
    hasMore: hasMore ?? this.hasMore,
  );
}
