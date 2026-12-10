import 'package:fitai/core/navigation/error_bottom_sheet_route.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('OK dismisses the default error sheet and returns to the same screen', (tester) async {
    const error = DisplayableError(message: 'Could not load workouts.', code: 'server.internal');
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => showErrorBottomSheet(context, error), child: const Text('Open')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('ЧТО-ТО ПОШЛО НЕ ТАК'), findsOneWidget);
    expect(find.text(error.message), findsOneWidget);
    expect(find.text(error.code!), findsNothing);
    expect(find.byType(UiKitButton), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorBottomSheet), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  });
}
