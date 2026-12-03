import 'package:fitai/features/progress/domain/model/progress_period.dart';

class AllExercisesInitialParams {
  const AllExercisesInitialParams({this.period = ProgressPeriod.month, this.recordExerciseIds = const {}});
  final ProgressPeriod period;
  final Set<String> recordExerciseIds;
  static AllExercisesInitialParams fromRouteExtra(Object? extra) =>
      extra is AllExercisesInitialParams ? extra : const AllExercisesInitialParams();
}
