import 'package:dartz/dartz.dart';

import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_repository.dart';

class DioExerciseRepository implements ExerciseRepository {
  const DioExerciseRepository(this._api);

  final DioService _api;

  @override
  Future<Either<WorkoutFailure, Exercise>> getById(String id) => _api.get(
    services: ApiServices.exercises,
    method: '/${Uri.encodeComponent(id)}',
    mappingFunc: (data) {
      final json = jsonObject(data);
      return Exercise(
        id: requiredString(json, 'id'),
        name: requiredString(json, 'name'),
        measurementType: requiredString(json, 'measurement_type'),
        imageUrl: json['img_url'] as String?,
        description: json['description'] as String?,
        warning: json['warning'] as String?,
        instructionText: json['instruction_text'] as String?,
        videoUrl: json['video_url'] as String?,
      );
    },
    errorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.loadExercise, error),
    httpErrorMappingFunc: (error) =>
        WorkoutFailure(WorkoutFailureType.loadExercise, error),
  );
}
