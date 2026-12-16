import 'package:flutter/services.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'agent_flow.dart';

void main() {
  testWidgets('Workout, agents, connect, new program, ask and open draft', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final (family, path) in [
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
    await agentFlow(tester);
  });
}
