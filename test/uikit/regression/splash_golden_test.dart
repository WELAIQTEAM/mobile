import 'package:fitai/features/splash/splash_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Assembled WELAIQ logo at the design viewport', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('splash_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: RepaintBoundary(key: ValueKey('splash'), child: SplashLayout()),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byKey(const ValueKey('splash')), matchesGoldenFile('goldens/pages/SplashPage/splash.png'));
  });
}
