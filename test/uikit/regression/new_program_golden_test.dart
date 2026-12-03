import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/new_program_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('New program with the running prompt', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (family, path) in [
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
    await tester.pumpWidget(
      const MaterialApp(
        home: RepaintBoundary(key: ValueKey('new-program'), child: NewProgramScene()),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('new-program')),
      matchesGoldenFile('goldens/pages/NewProgramPage/new_program.png'),
    );
  });
}
