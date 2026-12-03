import 'package:fitai/features/progress/progress/progress_week.dart';

class MetricDetailInitialParams {
  const MetricDetailInitialParams(this.measure, {this.week});
  final ProgressMeasure measure;
  final ProgressWeek? week;
  static MetricDetailInitialParams fromRouteExtra(Object? extra, ProgressMeasure measure) =>
      extra is MetricDetailInitialParams && extra.measure == measure ? extra : MetricDetailInitialParams(measure);
}
