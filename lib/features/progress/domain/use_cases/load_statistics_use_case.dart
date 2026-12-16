import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/domain/model/failures/load_statistics_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';

class LoadStatisticsUseCase {
  const LoadStatisticsUseCase(this._historyUseCase, this._musclesUseCase);

  final LoadWorkoutHistoryUseCase _historyUseCase;
  final GetCatalogMusclesUseCase _musclesUseCase;

  Future<Either<LoadStatisticsFailure, StatisticsSource>> execute() async {
    final (history, muscles) = await (
      _historyUseCase.loadRange(0, DateTime.now().millisecondsSinceEpoch),
      _musclesUseCase.execute(),
    ).wait;
    return history.fold<Either<LoadStatisticsFailure, StatisticsSource>>(
      (failure) => left(LoadStatisticsFailure.unknown(failure.error)),
      (rows) => muscles.fold(
        (failure) => left(LoadStatisticsFailure.unknown(failure.error)),
        (names) => right((history: rows, muscles: names)),
      ),
    );
  }
}
