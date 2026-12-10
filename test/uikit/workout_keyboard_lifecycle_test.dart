import 'package:fitai/app.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('Backgrounding dismisses the weight and reps editors and keeps their values', (tester) async {
    var weight = 40;
    var reps = 8;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: StatefulBuilder(
              builder: (_, update) => Center(
                child: UiKitSetRow(
                  number: 1,
                  weight: weight,
                  repetitions: reps,
                  target: '40 kg × 8',
                  isActive: true,
                  onWeightChanged: (value) => update(() => weight = value),
                  onRepetitionsChanged: (value) => update(() => reps = value),
                  onComplete: () {},
                ),
              ),
            ),
          ),
        ),
      ],
    );
    getIt.registerSingleton<GoRouter>(router);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await getIt.unregister<GoRouter>();
      router.dispose();
    });
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const FitAiApp());
    await tester.pumpAndSettle();

    for (final (index, value) in [(0, '45'), (1, '10')]) {
      final field = find.byType(EditableText).at(index);
      await tester.enterText(field, value);
      await tester.pump();
      final editor = tester.widget<EditableText>(field);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(editor.focusNode.hasFocus, isTrue);

      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(editor.focusNode.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(editor.controller.text, value);
    }
    expect((weight, reps), (45, 10));
  });
}
