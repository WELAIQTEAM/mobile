import 'package:fitai/core/data/jsonable.dart';

class ListExercisesQuery implements Jsonable {
  const ListExercisesQuery({
    this.query,
    this.categoryId,
    this.muscleId,
    this.measurementType,
    this.limit = 50,
    this.offset = 0,
  });
  final String? query;
  final int? categoryId;
  final int? muscleId;
  final String? measurementType;
  final int limit;
  final int offset;
  @override
  Map<String, dynamic> toJson() => {
    'q': ?query,
    'category_id': ?categoryId,
    'muscle_id': ?muscleId,
    'measurement_type': ?measurementType,
    'limit': limit,
    'offset': offset,
  };
}
