import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Content receives the measured action height and gestures pass through the fade', (tester) async {
    var taps = 0;
    late EdgeInsets bodyInsets;
    const button = ValueKey('action');
    Future<void> render(double height, {double keyboard = 0}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              padding: EdgeInsets.only(bottom: keyboard == 0 ? 24 : 0),
              viewInsets: EdgeInsets.only(bottom: keyboard),
            ),
            child: UiKitScaffold(
              bottomActions: UiKitBottomActions(
                child: SizedBox(key: button, height: height),
              ),
              bodyBuilder: (_, insets) {
                bodyInsets = insets;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => taps++,
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        ),
      );
    }

    await render(52);
    final bar = find.byType(UiKitBottomActions);
    expect(bodyInsets.bottom, tester.getSize(bar).height);
    expect(tester.getBottomLeft(bar).dy - tester.getBottomLeft(find.byKey(button)).dy, 44);
    await tester.tapAt(tester.getTopLeft(bar) + const Offset(40, 12));
    expect(taps, 1);

    final previousHeight = bodyInsets.bottom;
    await render(108);
    expect(bodyInsets.bottom, previousHeight + 56);
    final screenBottom = tester.getBottomLeft(bar).dy;
    await render(108, keyboard: 180);
    expect(tester.getBottomLeft(bar).dy, screenBottom - 180);
    expect(tester.getBottomLeft(bar).dy - tester.getBottomLeft(find.byKey(button)).dy, 20);
  });
}
