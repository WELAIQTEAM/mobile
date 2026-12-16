import '../scenes/coach_onboarding_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('AgentSetup at the design viewport', (tester) async {
    configureCoachScene();
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('agent_setup_golden_test.dart');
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
    final scene = agentSetupScene();
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('agent_setup'), child: scene),
      ),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('agent_setup'));
    await expectLater(root, matchesGoldenFile('goldens/pages/AgentSetupPage/agent_setup.png'));
    String? copied;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = call.arguments['text'] as String?;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.tap(find.text('COPY PROMPT'));
    await tester.pump();
    expect(copied, contains('https://mindoo.ru/agent-setup/prompt.md'));
    expect(copied, contains('welaiq-mcp'));
    expect(copied, contains('first training program with workouts'));
    expect(find.text(copied!), findsOneWidget);

    expect(find.text('COPIED'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('COPIED'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('COPY PROMPT'), findsOneWidget);
    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('COPY PROMPT'));
    await tester.pumpAndSettle();
    expect(find.text('COPY PROMPT').hitTestable(), findsOneWidget);
  });
}
