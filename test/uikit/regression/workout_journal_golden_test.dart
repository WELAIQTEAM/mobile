import '../scenes/all_workouts_scene.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/workout_journal_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();

  testWidgets('Selecting dates across weeks preserves the position of every day', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = journalSize;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: workoutJournalScene()));
    await tester.pumpAndSettle();
    final days = [for (var day = 1; day <= 31; day++) find.text('$day').first];
    final positions = days.map(tester.getRect).toList();
    for (final day in [9, 8, 1, 31, 12, 10]) {
      await tester.tap(days[day - 1]);
      await tester.pumpAndSettle();
      expect(days.map(tester.getRect).toList(), positions, reason: 'Selected day $day');
    }
  });

  testWidgets('Journal history and date selection', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('workout_journal_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = journalSize;
    addTearDown(tester.view.reset);
    await _loadFonts();
    String? opened;
    const key = ValueKey('calendar');
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(
          key: key,
          child: workoutJournalScene(onWorkout: (w) => opened = w.id),
        ),
      ),
    );
    for (final entry in calendarScenarios.entries) {
      await tester.tap(find.text('${entry.value}').first);
      await tester.pumpAndSettle();
      await expectLater(find.byKey(key), matchesGoldenFile('goldens/pages/WorkoutJournalPage/${entry.key}.png'));
      switch (entry.key) {
        case 'journal':
          await tester.tap(find.text('LEGS & GLUTES'));
          expect(opened, 'today');
        case 'calendar_done':
          await tester.tap(find.text('MOBILITY FLOW'));
          expect(opened, 'done');
        case 'calendar_empty':
          expect(find.text('NO WORKOUT'), findsOneWidget);
        case 'calendar_planned':
          opened = null;
          await tester.tap(find.text('UPPER BODY PUSH'));
          expect(opened, isNull);
        case 'calendar_future_empty':
          expect(find.text('REST DAY'), findsOneWidget);
          expect(find.text('We’ll show workouts to pick from on Friday.'), findsOneWidget);
      }
    }
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('JANUARY'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('DECEMBER'), findsOneWidget);
  });
  testWidgets('All workouts month and completed session', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('workout_journal_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = allWorkoutsSize;
    addTearDown(tester.view.reset);
    await _loadFonts();
    String? selected;
    const key = ValueKey('historyMonth');
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(
          key: key,
          child: allWorkoutsScene(open: (id) => selected = id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byKey(key), matchesGoldenFile('goldens/pages/AllWorkoutsPage/all_workouts.png'));
    await tester.tap(find.text('UPPER BODY'));
    expect(selected, 'w9');
  });
}

Future<void> _loadFonts() async {
  for (final (family, asset) in [
    ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    (FontFamily.onest, 'assets/fonts/Onest.ttf'),
    (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
  ]) {
    await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
  }
}
