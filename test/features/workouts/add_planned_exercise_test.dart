import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/workouts/domain/model/failures/add_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/presentation/add_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout_overview/workout_exercise_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements WorkoutRepository {
  _Repository(this.result);
  final Either<AddPlannedExerciseFailure, String> result;
  (String, String)? added;
  @override
  Future<Either<AddPlannedExerciseFailure, String>> addPlannedExercise({
    required String workoutId,
    required String exerciseId,
    String? notes,
  }) async {
    added = (workoutId, exerciseId);
    return result;
  }
}

void main() {
  test('Adds the selected catalog exercise to the requested workout', () async {
    final repo = _Repository(right('created'));
    final result = await AddPlannedExerciseUseCase(repo).execute(workoutId: 'workout', exerciseId: 'exercise');
    expect(repo.added, ('workout', 'exercise'));
    expect(result, right('created'));
  });
  for (final error in [
    const ApiError(type: ApiErrorType.response, code: 'unrecognized', detail: 'internal detail'),
    const ApiError(type: ApiErrorType.cancelled),
  ]) {
    test('Maps ${error.type.name} errors without displaying the server detail', () async {
      final result = await AddPlannedExerciseUseCase(
        _Repository(left(AddPlannedExerciseFailure.unknown(error))),
      ).execute(workoutId: 'workout', exerciseId: 'exercise');
      result.fold((failure) {
        expect(failure.type, AddPlannedExerciseFailureType.unknown);
        expect(failure.error, same(error));
        expect(failure.displayableError().cancelled, error.type == ApiErrorType.cancelled);
        expect(failure.displayableError().message, isNot(contains('internal detail')));
      }, (_) => fail('Expected a failure'));
    });
  }
  testWidgets('Searching the catalog returns the selected exercise ID', (tester) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorkoutExercisePicker(
            load: (query, offset, limit) async => [
              if (query == 'squat')
                const CatalogExerciseSummary(
                  id: 'squat-id',
                  name: 'Goblet squat',
                  categoryId: 1,
                  measurementType: 'reps',
                ),
            ],
            onSelected: (id) => selected = id,
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'squat');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Goblet squat'));
    expect(selected, 'squat-id');
  });
}
