import '../scenes/coach_onboarding_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('ChatGptSetup at the design viewport', (tester) async {
    configureCoachScene();
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('chat_gpt_setup_golden_test.dart');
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
    final scene = chatGptSetupScene();
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('chat_gpt_setup'), child: scene),
      ),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('chat_gpt_setup'));
    await expectLater(root, matchesGoldenFile('goldens/pages/ChatGptSetupPage/chat_gpt_setup.png'));
    String? copied;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = call.arguments['text'] as String?;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.tap(find.text('COPY LINK'));
    await tester.pump();
    expect(copied, exampleLink);
  });
}
