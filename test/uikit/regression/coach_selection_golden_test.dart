import '../scenes/coach_onboarding_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('CoachSelection at the design viewport', (tester) async {
    configureCoachScene();
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('coach_selection_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = coachSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
    final scene = coachSelectionScene();
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('coach_selection'), child: scene),
      ),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('coach_selection'));
    await expectLater(root, matchesGoldenFile('goldens/pages/CoachSelectionPage/coach_selection.png'));
    for (final label in ['Claude', 'Gemini', 'Another AI agent', 'ChatGPT']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('CONNECT ${label.toUpperCase()}'), findsOneWidget);
    }
  });
}
