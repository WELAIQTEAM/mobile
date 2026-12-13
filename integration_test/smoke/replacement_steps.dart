import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixture.dart';
import 'workout_steps.dart';

class ReplacementSteps {
  ReplacementSteps(this.workout, this.fixture, {required this.future});

  final WorkoutSteps workout;
  final WorkoutFixture fixture;
  final bool future;

  WidgetTester get tester => workout.tester;
  Finder get toggle => find.byType(CupertinoSwitch);
  Finder get similar => find.text('SIMILAR · FITS YOUR EQUIPMENT');
  Finder get replace => workout.button('Replace');
  Finder get card => find.byKey(const ValueKey('row'));

  Map<String, Future<void> Function()> get definitions => {
    'я вошёл в приложение и нет активной тренировки': workout.ready,
    'я открыл обзор тренировки с приседаниями': overview,
    'я выбираю замену и отменяю её': cancel,
    'я нахожу Hip thrust локальным поиском среди альтернатив': search,
    if (future)
      'я подтверждаю замену и для будущих тренировок': confirm
    else
      'я подтверждаю замену только для текущей тренировки': confirm,
    'в обзоре у Hip thrust два подхода по 60 кг на 12 и 65 кг на 10': preview,
    'при старте отправлены выбранная строка и область замены, а подходы сохранены': start,
  };

  Future<void> overview() async {
    await workout.openOverview();
    await workout.until('Squat row', () => card.evaluate().isNotEmpty);
    await Scrollable.ensureVisible(tester.element(card), alignment: .5);
    await tester.pump();
    expect(tester.widget<UiKitExerciseCard>(card).row.title, 'Squat');
  }

  Future<void> open() async {
    await workout.tap(find.descendant(of: card, matching: find.byTooltip('Exercise actions')));
    await workout.tap(find.text('Replace exercise'));
    await workout.until('alternatives without equipment', () => similar.evaluate().isNotEmpty);
    expect(find.text('BEST MATCH'), findsOneWidget);
    expect(find.text('Search all exercises'), findsOneWidget);
    expect(tester.widget<CupertinoSwitch>(toggle).value, isFalse);
    expect(replace, findsNothing);
  }

  Future<void> cancel() async {
    await open();
    await workout.tap(find.text('Hip bridge'));
    expect(replace, findsOneWidget);
    await workout.tap(toggle);
    await workout.tap(find.byWidgetPredicate((w) => w is UiKitIconButton && w.label == 'Back'));
    await workout.until('unchanged overview', () => card.evaluate().isNotEmpty);
    expect(tester.widget<UiKitExerciseCard>(card).row.title, 'Squat');
    expect(fixture.requests.where((r) => r.method != 'GET'), isEmpty);
  }

  Future<void> search() async {
    await open();
    final reads = fixture.requests.where((r) => r.path.startsWith('/api/v1/exercises'));
    final before = reads.length;
    tester.testTextInput.register();
    addTearDown(tester.testTextInput.unregister);
    final field = find.byType(TextField);
    await tester.enterText(field, 'missing');
    await workout.until('empty search', () => find.text('No exercises found').evaluate().isNotEmpty);
    await workout.tap(find.byTooltip('Clear'));
    expect(similar, findsOneWidget);
    await tester.enterText(field, 'HIP');
    await workout.until('local results', () => find.text('2 RESULTS').evaluate().isNotEmpty);
    expect(similar, findsNothing);
    expect(find.text('BEST MATCH'), findsNothing);
    await workout.tap(find.text('Hip thrust'));
    expect(replace, findsOneWidget);
    expect(reads.length, before);
    expect(reads.where((r) => r.path == '/api/v1/exercises/squat/alternatives'), hasLength(2));
  }

  Future<void> confirm() async {
    if (future) await workout.tap(toggle);
    expect(tester.widget<CupertinoSwitch>(toggle).value, future);
    await workout.tap(replace);
  }

  Future<void> preview() async {
    await workout.until(
      'Hip thrust preview',
      () => card.evaluate().isNotEmpty && tester.widget<UiKitExerciseCard>(card).row.title == 'Hip thrust',
    );
    final row = tester.widget<UiKitExerciseCard>(card).row;
    expect(row.subtitle.replaceAll('\u00a0', ' '), '60 kg × 12, 65 × 10');
    final request = fixture.requests.where((r) => r.method != 'GET').single;
    expect(request.method, 'POST');
    expect(request.path, '/api/v1/workouts/replacement-preview');
    expect(request.data, {'template_id': 't', 'template_exercise_id': 'row', 'exercise_id': 'thrust'});
    workout.record('preview', {'row': 'row', 'exercise': 'thrust', 'targets': row.subtitle});
  }

  Future<void> start() async {
    await workout.startFromOverview();
    final writes = fixture.requests.where((r) => r.method != 'GET');
    expect(writes, hasLength(2));
    final request = writes.last;
    expect(request.method, 'POST');
    expect(request.path, '/api/v1/workouts');
    expect(request.headers['Idempotency-Key'], isNotEmpty);
    expect(request.data['template_id'], 't');
    final replacement = request.data['replacements'].single;
    expect(replacement['template_exercise_id'], 'row');
    expect(replacement['exercise_id'], 'thrust');
    expect(replacement['use_in_future_workouts'] ?? false, future);
    final plan = workout.session!.plan.single;
    expect(plan.exerciseId, 'thrust');
    expect(plan.workingSets.map((s) => (s.targetWeightKg, s.reps)), [(60, 12), (65, 10)]);
    workout.record('replacement', {'plan': plan.id, 'exercise': plan.exerciseId, 'future': future});
  }
}
