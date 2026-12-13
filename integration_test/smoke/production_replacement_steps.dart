import 'package:dio/dio.dart';
import 'package:fitai/core/config/app_environment.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/journal/domain/repositories/workout_history_repository.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_page.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_page.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workout_steps.dart';

typedef _Choice = ({PlannedExercise row, String name, CatalogExerciseAlternative alternative});

class ProductionReplacementSteps {
  ProductionReplacementSteps(this.workout);
  final WorkoutSteps workout;
  WidgetTester get tester => workout.tester;
  late WorkoutTemplate original;
  final choices = <_Choice>[];
  final history = <String, List<WorkoutHistorySet>>{};
  final preview = <PlannedExercise>[];
  int reads = 0;
  int previews = 0;
  int starts = 0;

  Map<String, Future<void> Function()> get definitions => {
    'я вошёл в приложение и нет активной тренировки': ready,
    'в обзоре есть две строки с доступными альтернативами': prepare,
    'я отменяю выбор и повторно выбираю упражнение только на сегодня': () => replace(0),
    'я заменяю вторую строку также для будущих тренировок': () => replace(1),
    'до старта шаблон не изменился': beforeStart,
    'после старта в тренировке заменены обе строки, в шаблоне только вторая': start,
  };

  WorkoutOverviewViewState get overview {
    final builder = find.byType(BlocBuilder<WorkoutOverviewViewModel, WorkoutOverviewViewState>);
    return tester.widget<BlocBuilder<WorkoutOverviewViewModel, WorkoutOverviewViewState>>(builder.first).bloc!.state;
  }

  Finder get layout => find.byType(WorkoutReplaceExerciseLayout);

  Future<void> ready() async {
    expect(getIt<ApiEndpoints>().environment, AppEnvironment.production);
    await workout.ready();
    getIt<Dio>().interceptors.add(
      InterceptorsWrapper(
        onRequest: (r, h) {
          if (r.path.startsWith('/api/v1/exercises')) reads++;
          if (r.method == 'POST' && r.path == '/api/v1/workouts/replacement-preview') previews++;
          if (r.method == 'POST' && r.path == '/api/v1/workouts') starts++;
          h.next(r);
        },
        onResponse: (r, h) {
          if (r.requestOptions.method == 'POST' && r.requestOptions.path.startsWith('/api/v1/workouts')) {
            workout.record('http', {'status': r.statusCode, 'path': r.requestOptions.path});
          }
          h.next(r);
        },
        onError: (e, h) {
          final data = e.response?.data;
          workout.record('httpError', {
            'status': e.response?.statusCode,
            'path': e.requestOptions.path,
            'code': data is Map ? data['code'] : null,
          });
          h.next(e);
        },
      ),
    );
  }

  Future<WorkoutTemplate> readTemplate() async => (await getIt<ProgramRepository>().template(
    original.programId!,
    original.id,
  )).fold((f) => throw StateError('Template read: ${f.error.code}'), (t) => t);

  Future<void> prepare() async {
    await workout.openOverview();
    original = overview.workout! as WorkoutTemplate;
    workout.record('template', {'id': original.id, 'rows': original.plan.length});
    final until = DateTime.now().millisecondsSinceEpoch;
    for (var offset = 0; ; offset += 50) {
      final page = (await getIt<WorkoutHistoryRepository>().list(
        startedFromMs: 0,
        startedToMs: until,
        offset: offset,
        limit: 50,
      )).fold((f) => throw StateError('History read: ${f.error.code}'), (rows) => rows);
      for (final session in page) {
        for (final exercise in session.exercises) {
          final id = exercise.exerciseId;
          if (id == null || history.containsKey(id)) continue;
          final sets = exercise.sets.where((s) => s.outcome == WorkoutSetOutcome.performed).toList();
          if (sets.isNotEmpty) history[id] = sets;
        }
      }
      if (page.length < 50) break;
    }
    final available = <_Choice>[];
    final names = overview.exercises.map((e) => e.exercise.name).toList();
    for (final item in overview.exercises) {
      if (item.planned.workingSets.isEmpty || names.where((n) => n == item.exercise.name).length != 1) continue;
      final options = (await getIt<CatalogRepository>().alternatives(
        item.exercise.id,
      )).fold((f) => throw StateError('Alternatives: ${f.error.code}'), (rows) => rows);
      final valid = options.where(
        (a) =>
            a.measurementType == item.exercise.measurementType &&
            a.id != item.exercise.id &&
            !names.contains(a.name) &&
            options.where((b) => b.name == a.name).length == 1,
      );
      workout.record('options', {'row': item.planned.id, 'count': options.length, 'compatible': valid.length});
      for (final a in valid) {
        available.add((row: item.planned, name: item.exercise.name, alternative: a));
      }
    }
    for (final known in [true, false]) {
      final sorted = available
          .where((c) => !choices.any((x) => x.row.id == c.row.id || x.alternative.id == c.alternative.id))
          .toList();
      int score(_Choice c) =>
          (history.containsKey(c.alternative.id) == known ? 10 : 0) +
          (c.alternative.measurementType == 'reps_weight'
              ? 2
              : c.alternative.measurementType == 'reps'
              ? 1
              : 0);
      sorted.sort((a, b) => score(b).compareTo(score(a)));
      if (sorted.isEmpty) throw StateError('Need two distinct alternatives on different rows');
      choices.add(sorted.first);
    }
    tester.testTextInput.register();
    addTearDown(tester.testTextInput.unregister);
  }

  Future<void> _open(_Choice c) async {
    final row = find.byWidgetPredicate((w) => w is UiKitOverviewExerciseRow && w.title == c.name);
    final scroll = find.descendant(of: find.byType(WorkoutOverviewPage), matching: find.byType(CustomScrollView)).first;
    final position = tester
        .state<ScrollableState>(find.descendant(of: scroll, matching: find.byType(Scrollable)).first)
        .position;
    position.jumpTo(0);
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 35 && row.evaluate().isEmpty; i++) {
      await tester.drag(scroll, const Offset(0, -280));
      await tester.pump(const Duration(milliseconds: 300));
    }
    if (row.evaluate().isEmpty) throw StateError('Missing overview row ${c.row.id}');
    await Scrollable.ensureVisible(tester.element(row), alignment: .5);
    await tester.pump(const Duration(milliseconds: 250));
    await workout.tap(find.descendant(of: row, matching: find.byTooltip('Exercise actions')));
    await workout.tap(find.text('Replace exercise'));
    await workout.until(
      'production alternatives',
      () => layout.evaluate().isNotEmpty && !tester.widget<WorkoutReplaceExerciseLayout>(layout).state.isLoading,
    );
    final state = tester.widget<WorkoutReplaceExerciseLayout>(layout).state;
    expect(state.exercise?.planned.id, c.row.id);
    expect(state.useInFutureWorkouts, isFalse);
    expect(state.alternatives.map((a) => a.id), contains(c.alternative.id));
    final before = reads;
    await tester.enterText(find.byType(TextField), 'zzzz_no_match_zzzz');
    await workout.until('empty search', () => find.text('No exercises found').evaluate().isNotEmpty);
    await workout.tap(find.byTooltip('Clear'));
    await tester.enterText(find.byType(TextField), c.alternative.name);
    await workout.until('filtered alternatives', () => find.textContaining('RESULT').evaluate().isNotEmpty);
    await workout.tap(find.byWidgetPredicate((w) => w is UiKitExerciseItem && w.title == c.alternative.name));
    expect(reads, before);
    expect(tester.widget<WorkoutReplaceExerciseLayout>(layout).state.selectedId, c.alternative.id);
  }

  List<(num?, int?)> targets(PlannedExercise row) => row.workingSets.map((s) => (s.targetWeightKg, s.reps)).toList();

  Future<void> replace(int index) async {
    final c = choices[index];
    final future = index == 1;
    await _open(c);
    if (!future) {
      await workout.tap(find.byWidgetPredicate((w) => w is UiKitIconButton && w.label == 'Back'));
      await workout.until('cancel', () => layout.evaluate().isEmpty);
      expect(previews, 0);
      expect((overview.workout! as WorkoutTemplate).replacements, isEmpty);
      await _open(c);
    } else {
      await workout.tap(find.byType(CupertinoSwitch));
    }
    expect(tester.widget<WorkoutReplaceExerciseLayout>(layout).state.useInFutureWorkouts, future);
    await workout.tap(workout.button('Replace'));
    await workout.until('replacement preview', () => layout.evaluate().isEmpty);
    final edited = overview.workout! as WorkoutTemplate;
    final row = edited.plan.singleWhere((r) => r.id == c.row.id);
    expect(row.exerciseId, c.alternative.id);
    expect(edited.futureRows.contains(row.id), future);
    expect(row.workingSets.length, c.row.workingSets.length);
    final prior = history[c.alternative.id] ?? [];
    workout.record('preview', {
      'row': row.id,
      'from': c.name,
      'to': c.alternative.name,
      'future': future,
      'previousSets': prior.length,
      'targets': targets(row).map((v) => v.toString()).toList(),
    });
    if (['reps', 'reps_weight'].contains(c.alternative.measurementType)) {
      for (final (i, set) in row.workingSets.indexed) {
        final source = prior.elementAtOrNull(i) ?? prior.lastOrNull;
        expect(set.reps, source?.repetitions ?? 0);
        if (c.alternative.measurementType == 'reps_weight') expect(set.targetWeightKg, source?.weightKg ?? 0);
      }
    }
    preview.add(row);
  }

  Map<String, String> ids(WorkoutTemplate t) => {for (final row in t.plan) row.id: row.exerciseId};

  Future<void> beforeStart() async {
    expect(starts, 0);
    expect(previews, 2);
    expect(ids(await readTemplate()), ids(original));
    workout.record('unchangedBeforeStart', true);
  }

  Future<void> start() async {
    await workout.startFromOverview();
    final active = workout.session!;
    final saved = (await getIt<WorkoutRepository>().getById(
      active.id,
    )).fold((f) => throw StateError('Workout read: ${f.error.code}'), (w) => w);
    final template = await readTemplate();
    for (final (index, row) in saved.plan.indexed) {
      final expected = preview.where((p) => p.id == original.plan[index].id).firstOrNull;
      if (expected != null) {
        workout.record('sessionRow', {
          'position': row.position,
          'matches': row.exerciseId == expected.exerciseId,
          'targets': targets(row).map((v) => v.toString()).toList(),
        });
      }
    }
    workout.record('readback', {
      'session': saved.id,
      'template': template.id,
      'starts': starts,
      'changedRows': template.plan.where((r) => ids(original)[r.id] != r.exerciseId).map((r) => r.id).toList(),
    });
    expect(starts, 1);
    expect(saved.templateId, original.id);
    expect(saved.executions.expand((e) => e.sets), isEmpty);
    for (final row in preview) {
      final position = original.plan.indexWhere((r) => r.id == row.id);
      for (final w in [active, saved]) {
        final actual = w.plan.singleWhere((r) => r.position == position);
        expect(actual.exerciseId, row.exerciseId);
        expect(targets(actual), targets(row));
      }
    }
    expect(ids(template), {...ids(original), preview.last.id: preview.last.exerciseId});
  }
}
