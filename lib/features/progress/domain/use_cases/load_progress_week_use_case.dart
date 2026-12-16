import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_week_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_week_data.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/use_cases/calculate_progress_week_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

class LoadProgressWeekUseCase {
  const LoadProgressWeekUseCase(this._store, this._loadMonth, this._calculateWeekUseCase);

  final ProgressReadStore _store;
  final Future<Either<LoadHomeFailure, HomeContent>> Function(DateTime month) _loadMonth;
  final CalculateProgressWeekUseCase _calculateWeekUseCase;

  Future<Either<LoadProgressWeekFailure, ProgressWeekData>> execute(
    DateTime start, {
    bool force = false,
    required bool Function() isCurrent,
  }) async {
    const cancelled = LoadProgressWeekFailure.unknown(ApiError(type: ApiErrorType.cancelled));
    bool obsolete() => _store.closed || !isCurrent();
    if (obsolete()) return left(cancelled);
    try {
      final history = await _store.readStatistics(
        policy: force ? ProgressReadPolicy.refresh : ProgressReadPolicy.preferCache,
      );
      if (obsolete()) return left(cancelled);
      if (history.getFailure() case final failure?) return left(LoadProgressWeekFailure.history(failure.error));

      final end = progressDay(start, 6);
      final months = {DateTime(start.year, start.month), DateTime(end.year, end.month)};
      final plans = <Workout>[];
      for (final month in months) {
        final result = await _loadMonth(month);
        if (obsolete()) return left(cancelled);
        if (result.getFailure() case final failure?) return left(LoadProgressWeekFailure.plans(failure.error));
        plans.addAll(result.getSuccess()!.workouts);
      }
      return right(_calculateWeekUseCase.execute(start, history.getSuccess()!, plans, now: DateTime.now()));
    } catch (_) {
      return left(const LoadProgressWeekFailure.unknown(ApiError(type: ApiErrorType.unknown)));
    }
  }
}
