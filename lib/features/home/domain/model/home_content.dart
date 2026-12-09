import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

class HomeContent {
  const HomeContent({
    required this.workouts,
    this.muscleNames = const {},
    this.templates = const [],
    this.recommendedId,
    this.date,
  });

  final List<WorkoutTemplate> templates;
  final String? recommendedId;
  final DateTime? date;
  final Map<int, String> muscleNames;
  final List<Workout> workouts;
}
