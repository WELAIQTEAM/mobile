import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';

abstract class ProgressViewState {
  ProgressPeriod get period;
  ProgressSummary? get summary;
  List<ExerciseProgress> get exercises;
  FutureResult<void> get summaryStatus;
  FutureResult<void> get listStatus;
  bool get summaryError;
  bool get listError;
  bool get hasMore;
}

class ProgressPresentationViewState implements ProgressViewState {
  const ProgressPresentationViewState({
    required this.period,
    this.summary,
    this.exercises = const [],
    this.summaryStatus = const FutureResult.empty(),
    this.listStatus = const FutureResult.empty(),
    this.summaryError = false,
    this.listError = false,
    this.hasMore = false,
  });
  factory ProgressPresentationViewState.initial(ProgressInitialParams params) =>
      const ProgressPresentationViewState(period: ProgressPeriod.month);
  @override
  final ProgressPeriod period;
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
  ProgressPresentationViewState copyWith({
    ProgressPeriod? period,
    ProgressSummary? summary,
    List<ExerciseProgress>? exercises,
    FutureResult<void>? summaryStatus,
    FutureResult<void>? listStatus,
    bool? summaryError,
    bool? listError,
    bool? hasMore,
  }) => ProgressPresentationViewState(
    period: period ?? this.period,
    summary: summary ?? this.summary,
    exercises: exercises ?? this.exercises,
    summaryStatus: summaryStatus ?? this.summaryStatus,
    listStatus: listStatus ?? this.listStatus,
    summaryError: summaryError ?? this.summaryError,
    listError: listError ?? this.listError,
    hasMore: hasMore ?? this.hasMore,
  );
}
