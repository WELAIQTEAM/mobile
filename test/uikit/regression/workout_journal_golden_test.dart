import 'package:fitai/features/journal/list/workout_journal_card.dart';
import 'package:fitai/features/journal/list/workout_journal_calendar.dart';
import 'package:fitai/features/journal/list/workout_journal_statistics.dart';
import 'dart:convert';
import 'dart:io';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/workout_journal_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();

  testWidgets('Journal history and date selection', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('workout_journal_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = journalSize;
    addTearDown(tester.view.reset);
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
    final images =
        jsonDecode(File('test/uikit/scenes/completion_muscles.json').readAsStringSync()) as Map<String, dynamic>;
    String? opened;
    final scene = await tester.runAsync(
      () => workoutJournalScene(images['back'] as String, images['front'] as String, onDetails: (id) => opened = id),
    );
    const key = ValueKey('journal');
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: key, child: scene!),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byKey(key), matchesGoldenFile('goldens/pages/WorkoutJournalPage/journal.png'));
    await compareComponents(tester, find.byKey(key), [
      (find.byType(WorkoutJournalStatistics), 'WorkoutJournalStatistics/all_time'),
      (find.byType(WorkoutJournalCalendar), 'WorkoutJournalCalendar/month'),
      (find.byType(WorkoutJournalCard).first, 'WorkoutJournalCard/session'),
    ]);
    await tester.tap(find.text('20').first);
    await tester.pumpAndSettle();
    expect(find.text('No workout on this day'), findsNothing);
    await tester.tap(find.text('LEGS & GLUTES').first);
    expect(opened, 'nov-20');
  });
}
