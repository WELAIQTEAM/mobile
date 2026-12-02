import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';

abstract class ProgressViewState {
  ProgressPeriod get selectedPeriod;
  ProgressPeriod get period;
  ProgressSummary? get summary;
  List<ExerciseProgress> get exercises;
  FutureResult<void> get summaryStatus;
  FutureResult<void> get listStatus;
  bool get summaryError;
  bool get listError;
  bool get hasMore;
  ProgressStatistics? get statistics;
  bool get statisticsError;
  bool get expanded;
  List<ExerciseProgress> get visibleExercises;
}

class ProgressPresentationViewState implements ProgressViewState {
  const ProgressPresentationViewState({
    required this.period,
    ProgressPeriod? selectedPeriod,
    this.statistics,
    this.statisticsError = false,
    this.expanded = false,
    this.summary,
    this.exercises = const [],
    this.summaryStatus = const FutureResult.empty(),
    this.listStatus = const FutureResult.empty(),
    this.summaryError = false,
    this.listError = false,
    this.hasMore = false,
  }) : selectedPeriod = selectedPeriod ?? period;
  factory ProgressPresentationViewState.initial(ProgressInitialParams params) =>
      const ProgressPresentationViewState(period: ProgressPeriod.month);
  @override
  final ProgressPeriod period;
  @override
  final ProgressPeriod selectedPeriod;
  @override
  final ProgressSummary? summary;
  @override
  final List<ExerciseProgress> exercises;
  @override
  final FutureResult<void> summaryStatus;
  @override
  final FutureResult<void> listStatus;
  @override
  final bool summaryError;
  @override
  final bool listError;
  @override
  final bool hasMore;
  @override
  final ProgressStatistics? statistics;
  @override
  final bool statisticsError, expanded;
  @override
  List<ExerciseProgress> get visibleExercises => expanded ? exercises : exercises.take(4).toList(growable: false);

  ProgressPresentationViewState copyWith({
    ProgressPeriod? selectedPeriod,
    ProgressSummary? summary,
    List<ExerciseProgress>? exercises,
    FutureResult<void>? summaryStatus,
    FutureResult<void>? listStatus,
    bool? summaryError,
    bool? listError,
    bool? hasMore,
    bool? expanded,
    bool? statisticsError,
    ProgressStatistics? statistics,
  }) => ProgressPresentationViewState(
    period: period,
    selectedPeriod: selectedPeriod ?? this.selectedPeriod,
    summary: summary ?? this.summary,
    exercises: exercises ?? this.exercises,
    summaryStatus: summaryStatus ?? this.summaryStatus,
    listStatus: listStatus ?? this.listStatus,
    summaryError: summaryError ?? this.summaryError,
    listError: listError ?? this.listError,
    hasMore: hasMore ?? this.hasMore,
    expanded: expanded ?? this.expanded,
    statistics: statistics ?? this.statistics,
    statisticsError: statisticsError ?? this.statisticsError,
  );
}
