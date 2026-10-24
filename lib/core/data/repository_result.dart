import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';

Future<Either<F, R>> captureRepository<F, R>(
  Future<R> Function() operation,
  F Function(Object error) mapFailure,
) async {
  try {
    return success(await operation());
  } catch (error) {
    return failure(mapFailure(error));
  }
}

Either<F, R> captureRepositorySync<F, R>(
  R Function() operation,
  F Function(Object error) mapFailure,
) {
  try {
    return success(operation());
  } catch (error) {
    return failure(mapFailure(error));
  }
}
