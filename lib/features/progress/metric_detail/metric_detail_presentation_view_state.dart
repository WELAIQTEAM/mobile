import 'package:fitai/features/progress/metric_detail/metric_detail_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';

abstract interface class MetricDetailViewState {
  ProgressWeek? get week;
  ProgressMeasure get measure;
}

class MetricDetailPresentationViewState implements MetricDetailViewState {
  const MetricDetailPresentationViewState(this.measure, this.week);
  factory MetricDetailPresentationViewState.initial(MetricDetailInitialParams p) =>
      MetricDetailPresentationViewState(p.measure, p.week);
  @override
  final ProgressMeasure measure;
  @override
  final ProgressWeek? week;
  MetricDetailPresentationViewState copyWith(ProgressWeek value) => MetricDetailPresentationViewState(measure, value);
}
