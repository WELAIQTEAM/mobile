import 'package:dartz/dartz.dart';

abstract interface class ExerciseVideoRepository {
  Future<Either<Object, Unit>> open(String url);
}
