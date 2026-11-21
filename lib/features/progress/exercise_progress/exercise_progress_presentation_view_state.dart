import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';

abstract class ExerciseProgressViewState {
  String get exerciseName;
  ProgressPeriod get period;
  ExerciseProgressDetails? get details;
  List<ProgressSet> get sets;
  FutureResult<void> get detailsStatus;
  FutureResult<void> get setsStatus;
  bool get detailsError;
  bool get setsError;
  bool get hasMore;
}

class ExerciseProgressPresentationViewState implements ExerciseProgressViewState {
  const ExerciseProgressPresentationViewState({
    required this.exerciseName,
    required this.period,
    this.details,
    this.sets = const [],
    this.detailsStatus = const FutureResult.empty(),
    this.setsStatus = const FutureResult.empty(),
    this.detailsError = false,
    this.setsError = false,
    this.hasMore = false,
  });
  factory ExerciseProgressPresentationViewState.initial(ExerciseProgressInitialParams params) =>
      ExerciseProgressPresentationViewState(exerciseName: params.exerciseName, period: ProgressPeriod.month);
  @override
  final String exerciseName;
  @override
  final ProgressPeriod period;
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
    List<ProgressSet>? sets,
    FutureResult<void>? detailsStatus,
    FutureResult<void>? setsStatus,
    bool? detailsError,
    bool? setsError,
    bool? hasMore,
  }) => ExerciseProgressPresentationViewState(
    exerciseName: exerciseName,
    period: period,
    details: details ?? this.details,
    sets: sets ?? this.sets,
    detailsStatus: detailsStatus ?? this.detailsStatus,
    setsStatus: setsStatus ?? this.setsStatus,
    detailsError: detailsError ?? this.detailsError,
    setsError: setsError ?? this.setsError,
    hasMore: hasMore ?? this.hasMore,
  );
}
