import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/ai_agents_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  for (final scene in {...agentScenes, 'ai_agents_empty': 'AiAgentsPage'}.entries) {
    testWidgets(scene.key, (tester) async {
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
      final selected = <CoachAssistant>[];
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: const ValueKey('agents'),
            child: AgentScene(scene.key, onSelect: selected.add),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('agents')),
        matchesGoldenFile('goldens/pages/${scene.value}/${scene.key}.png'),
      );
      if (scene.key == 'ai_agents_empty') {
        expect(find.text('CHOOSE YOUR ASSISTANT'), findsOneWidget);
        expect(find.text('CONNECTED'), findsNothing);
        expect(find.text('NOT CONNECTED'), findsNothing);
        expect(find.text('Connect to use as your coach'), findsNothing);
        expect(find.text('Any assistant that supports MCP'), findsOneWidget);
        expect(find.text('Connect'), findsNWidgets(4));
        await tester.tap(find.text('Connect').at(3));
        await tester.tap(find.text('Another AI agent'));
        await tester.pumpAndSettle();
        expect(selected, [CoachAssistant.grok, CoachAssistant.other]);
      }
    });
  }
}
