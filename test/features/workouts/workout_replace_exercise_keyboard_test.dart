import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_page.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('replacement search accepts input after the keyboard opens without a second tap', (tester) async {
    addTearDown(tester.view.resetViewInsets);
    var state = const WorkoutReplaceExercisePresentationViewState(exercise: null, isLoading: false);
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => WorkoutReplaceExerciseLayout(
            state: state,
            onSearch: (query) => setState(() => state = state.copyWith(query: query)),
            onBack: () {},
            onSelect: (_) {},
            onFuture: (_) {},
            onSave: () {},
            onRetry: () {},
          ),
        ),
      ),
    );

    expect(find.byType(UiKitBottomActions), findsOneWidget);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.pumpAndSettle();
    expect(find.byType(UiKitBottomActions), findsNothing);
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    // WidgetTester.enterText would request focus again and mask a lost connection.
    tester.testTextInput.enterText('hip');
    await tester.pump();
    expect(state.query, 'hip');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.byType(UiKitBottomActions), findsOneWidget);
    expect(find.text('hip'), findsOneWidget);
  });
}
