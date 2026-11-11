import 'package:fitai/features/workouts/domain/model/workout_summary.dart';

class HomeContent {
  const HomeContent({required this.workouts});

  final List<WorkoutSummary> workouts;
}
