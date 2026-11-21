import 'package:dartz/dartz.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';

class LoadProgressSummaryUseCase {
  const LoadProgressSummaryUseCase(this._repository);
  final ProgressRepository _repository;
  Future<Either<LoadProgressSummaryFailure, ProgressSummary>> execute(ProgressPeriod period) =>
      _repository.summary(period);
}
