import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_muscles_failure.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';
import 'package:fitai/features/progress/domain/use_cases/list_progress_exercises_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_summary_use_case.dart';
import 'package:fitai/features/progress/progress/progress_view_model.dart';
import 'package:fitai/features/progress/progress/progress_navigator.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends Fake implements ProgressRepository {
  final month = Completer<Either<LoadProgressSummaryFailure, ProgressSummary>>();
  @override
  Future<Either<LoadProgressSummaryFailure, ProgressSummary>> summary(ProgressPeriod period) async =>
      period == ProgressPeriod.month ? month.future : right(snapshot(7));
  @override
  Future<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>> exercises(
    ProgressPeriod period, {
    String? cursor,
  }) async => right(const ProgressPageData(items: []));
  ProgressSummary snapshot(double kg) => ProgressSummary(
    range: const ProgressRange(fromMs: 0, toMs: 1),
    totalLiftedKg: kg,
    chart: const [],
    best: const [],
  );
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> loadRange(int start, int end) async => right([]);
}

class _Muscles extends Fake implements GetCatalogMusclesUseCase {
  @override
  Future<Either<GetCatalogMusclesFailure, List<CatalogMuscle>>> execute() async => right([]);
}

class _Navigator extends Fake implements ProgressNavigator {}

void main() {
  test('Late monthly summary cannot replace the selected weekly summary', () async {
    final repo = _Repo();
    final vm = ProgressViewModel(
      const ProgressPresentationViewState(period: ProgressPeriod.month),
      _Navigator(),
      LoadProgressSummaryUseCase(repo),
      ListProgressExercisesUseCase(repo),
      _History(),
      _Muscles(),
    );
    addTearDown(vm.close);
    final original = vm.refresh();
    final loaded = vm.stream.firstWhere((s) => s.period == ProgressPeriod.week && s.statistics != null);
    vm.selectPeriod(ProgressPeriod.week);
    await loaded.timeout(const Duration(seconds: 3));
    repo.month.complete(right(repo.snapshot(30)));
    await original;
    expect(vm.state.period, ProgressPeriod.week);
    expect(vm.state.summary?.totalLiftedKg, 7);
  });
}
