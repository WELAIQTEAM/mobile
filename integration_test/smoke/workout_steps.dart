import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/home/home/home_page.dart';
import 'package:fitai/features/progress/progress/progress_layout.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_view.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_page.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:fitai/uikit/components/workout/ui_kit_workout_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class WorkoutSteps {
  WorkoutSteps(this.tester, this.record);
  final WidgetTester tester;
  final void Function(String, Object?) record;
  late ProgressWeek before;
  late String id, title, plannedSetId;
  late DateTime started;

  Map<String, Future<void> Function()> get definitions => {
    'я вошёл в приложение и нет активной тренировки': ready,
    'я запомнил показатели текущей недели в Progress': baseline,
    'я начинаю доступную тренировку с главной': start,
    'я записываю один рабочий подход с предложенными значениями': log,
    'я завершаю тренировку с пропуском оставшихся подходов': finish,
    'я сохраняю результат с учётом в статистике': save,
    'в Progress за эту неделю добавились эта тренировка и один подход': verify,
  };

  Map<String, Future<void> Function()> get saveActive => {
    'на главной есть активная тренировка': resume,
    'я завершаю её с пропуском оставшихся подходов': () => finish(existing: true),
    'я сохраняю результат и активных тренировок больше нет': save,
  };

  Future<void> resume() async {
    await tap(find.text('RESUME'));
    await until('active session', () => session?.status == 'in_progress');
    id = session!.id;
    record('resumed', id);
  }

  Future<void> until(String target, bool Function() condition) async {
    final timer = Stopwatch()..start();
    while (!condition()) {
      if (timer.elapsed.inSeconds >= 30) throw StateError('Timeout: $target');
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  Finder button(String label) => find.byWidgetPredicate(
    (w) => w is UiKitButton && w.label == label && w.onPressed != null,
    description: label,
  );

  Future<void> tap(Finder finder) async {
    await until(finder.describeMatch(Plurality.many), () => finder.hitTestable().evaluate().isNotEmpty);
    await tester.tap(finder.hitTestable().first);
    await tester.pump(const Duration(milliseconds: 450));
  }

  Future<void> tab(String label) =>
      tap(find.descendant(of: find.byType(UiKitBottomNavigation), matching: find.text(label)));

  Future<void> idle() async {
    final active = await getIt<WorkoutRepository>().list(status: const ['in_progress'], limit: 1);
    active.fold((_) => throw StateError('Cannot check active workouts'), (items) {
      if (items.any((item) => item.status == 'in_progress')) throw StateError('Active workout exists');
      if (items.isNotEmpty) throw StateError('Unexpected status in active workout response');
    });
  }

  Future<void> ready() async {
    await until('Home', () => find.byType(HomePage).evaluate().isNotEmpty);
    await idle();
  }

  ProgressWeek? get week => tester.widgetList<ProgressLayout>(find.byType(ProgressLayout)).firstOrNull?.state.week;
  Map<String, int> totals(ProgressWeek w) => {'workouts': w.workouts, 'sets': w.sets};

  Future<void> baseline() async {
    await tab('Progress');
    await until('current week', () => week?.start == progressMonday(DateTime.now()));
    before = week!;
    record('before', totals(before));
    await tab('Workout');
  }

  Future<void> start() async {
    await openOverview();
    await startFromOverview();
  }

  Future<void> openOverview() async {
    final review = button('REVIEW WORKOUT');
    final available = find.byWidgetPredicate((w) => w is UiKitWorkoutCard && !w.day.startsWith('Done'));
    await until('Workout tab', () => find.byType(HomePage).evaluate().isNotEmpty);
    for (var n = 0; n < 3 && review.evaluate().isEmpty && available.evaluate().isEmpty; n++) {
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -260));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await until('available workout', () => review.evaluate().isNotEmpty || available.evaluate().isNotEmpty);
    final card = (review.evaluate().isNotEmpty ? review : available).first;
    await Scrollable.ensureVisible(tester.element(card), alignment: .5);
    await tester.pump(const Duration(milliseconds: 350));
    await tap(card);
    await until('start enabled', () => button('Start workout').hitTestable().evaluate().isNotEmpty);
  }

  Future<void> startFromOverview() async {
    await idle();
    record('starting', null);
    await tap(button('Start workout'));
    await until('active workout', () => session?.status == 'in_progress');
    id = session!.id;
    record('started', id);
    if (session!.executions.any((e) => e.sets.isNotEmpty)) throw StateError('Unexpected existing sets');
  }

  Workout? get session => tester.widgetList<WorkoutListView>(find.byType(WorkoutListView)).firstOrNull?.state.workout;

  Future<void> log() async {
    final exercise = session!.plan.firstWhere((item) => item.workingSets.isNotEmpty);
    plannedSetId = exercise.workingSets.first.id;
    final group = find.byKey(ValueKey(exercise.id));
    final action = find.descendant(
      of: group,
      matching: find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Log set 1' && w.properties.enabled == true,
        description: 'Log set 1',
      ),
    );
    final list = find.byKey(const PageStorageKey('active-workout-list'));
    for (var i = 0; i < 20 && group.evaluate().isEmpty; i++) {
      await tester.drag(list, const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await until('first working set', () => action.evaluate().isNotEmpty);
    await Scrollable.ensureVisible(tester.element(action.first), alignment: .5);
    await tester.pump();
    await tap(find.ancestor(of: action.first, matching: find.byType(InkWell)).first);
    await until('recorded set', () => find.byKey(ValueKey('${exercise.id}:$plannedSetId')).evaluate().isNotEmpty);
  }

  Future<void> finish({bool existing = false}) async {
    final initial = session!.executions
        .expand((e) => e.sets)
        .where((s) => s.outcome == WorkoutSetOutcome.performed)
        .map((s) => s.id)
        .toSet();
    record('finishing', id);
    await tap(find.text('FINISH'));
    final confirm = button('Finish workout');
    final summary = find.byType(WorkoutCompletionPage);
    await until(
      'finish confirmation or summary',
      () => confirm.hitTestable().evaluate().isNotEmpty || summary.evaluate().isNotEmpty,
    );
    if (summary.evaluate().isEmpty) await tap(confirm);
    await until('summary', () => summary.evaluate().isNotEmpty);
    final workout = tester.widget<WorkoutCompletionPage>(summary).initialParams.workout!;
    if (workout.id != id || workout.status != 'finished') throw StateError('Wrong finished workout');
    final performed = workout.executions.expand((e) => e.sets).where((s) => s.outcome == WorkoutSetOutcome.performed);
    if (existing) {
      expect(performed.map((s) => s.id), unorderedEquals(initial));
      record('preservedSets', initial.length);
    } else if (performed.length != 1 ||
        performed.single.plannedSetId != plannedSetId ||
        (performed.single.kind ?? 'working') != 'working') {
      throw StateError('Expected one performed working set');
    }
    started = workout.startedAt!;
    title = workout.title;
    record('finished', id);
  }

  Future<void> save() async {
    if (!tester.widget<WorkoutCompletionLayout>(find.byType(WorkoutCompletionLayout)).state.countInStats) {
      throw StateError('Excluded from stats');
    }
    await tap(button('Save workout'));
    await until('return to Home', () => find.byType(HomePage).evaluate().isNotEmpty);
    await idle();
  }

  Future<void> verify() async {
    await tab('Progress');
    await until('refreshed week', () {
      final w = week;
      return w != null &&
          w.start == before.start &&
          w.workouts == before.workouts + 1 &&
          w.sets == before.sets + 1 &&
          w.workoutsByDay.values
              .expand((day) => day)
              .any((entry) => entry.start.isAtSameMomentAs(started) && entry.title == title && entry.sets == 1);
    });
    final current = week!;
    await until(
      'visible workout count',
      () => find.textContaining('${current.workouts} OF ').hitTestable().evaluate().isNotEmpty,
    );
    final sets = find.byWidgetPredicate((w) => w is WeekMetricCard && w.measure == ProgressMeasure.sets);
    await tester.dragUntilVisible(sets, find.byType(ListView).first, const Offset(0, -250));
    expect(tester.widget<WeekMetricCard>(sets).week.sets, before.sets + 1);
    record('after', totals(current));
  }
}
