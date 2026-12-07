import 'dart:convert';
import 'dart:io';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/workout_completion_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  for (final scenario in ['summary', 'leave']) {
    testWidgets('Workout completion $scenario', (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('workout_completion_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = completionSize(scenario);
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
      final scene = await tester.runAsync(
        () => completionScene(images['back'] as String, images['front'] as String, scenario),
      );
      const key = ValueKey('completion');
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(key: key, child: scene!),
        ),
      );
      await tester.pumpAndSettle();
      if (scenario == 'leave') await openCompletionLeave(tester);
      await expectLater(find.byKey(key), matchesGoldenFile('goldens/pages/WorkoutCompletionPage/$scenario.png'));
      if (scenario == 'leave') {
        await tester.tap(find.text('DISCARD WORKOUT'));
        await tester.pumpAndSettle();
        expect(find.text('NOT SAVED YET'), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('NOT SAVED YET'), findsNothing);
      }
    });
  }
}
