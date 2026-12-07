import 'package:fitai/features/workouts/domain/model/workout.dart';

class HomeContent {
  const HomeContent({required this.workouts, this.muscleNames = const {}});

  final Map<int, String> muscleNames;
  final List<Workout> workouts;
}
