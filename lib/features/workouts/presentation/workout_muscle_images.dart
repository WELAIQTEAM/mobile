import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:flutter/painting.dart';

List<ImageProvider> workoutMuscleImages(WorkoutSummary workout) => muscleImagesForIds(workout.muscleIdsByEngagement);

List<ImageProvider> muscleImagesForIds(Iterable<int> muscleIds) => [
  for (final id in muscleIds)
    CachedNetworkImageProvider('https://mindoo.ru/static/muscles/$id.png'),
];
