import 'dart:ui' as ui;

import 'package:fitai/features/workouts/workout/video/workout_journal_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Journal keeps the video edge visible during a downward drag and at its lower stop', (tester) async {
    const frame = Key('video frame');
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(
          key: frame,
          child: Stack(
            children: [
              const Row(
                children: [
                  Expanded(
                    child: ColoredBox(color: Colors.black, child: SizedBox.expand()),
                  ),
                  Expanded(
                    child: ColoredBox(color: Colors.white, child: SizedBox.expand()),
                  ),
                ],
              ),
              WorkoutJournalPanel(
                onBack: () {},
                insets: EdgeInsets.zero,
                dock: const SizedBox(height: 64, width: double.infinity),
                headerBuilder: (_) => const SizedBox.shrink(),
                content: const SizedBox(height: 800),
              ),
            ],
          ),
        ),
      ),
    );
    final controller = tester.widget<DraggableScrollableSheet>(find.byType(DraggableScrollableSheet)).controller!;
    controller.jumpTo(1);
    await tester.pumpAndSettle();
    final drag = await tester.startGesture(const Offset(200, 90));
    await drag.moveBy(const Offset(0, 32));
    await tester.pump();
    await drag.moveBy(const Offset(0, 440));
    await tester.pump();
    expect(controller.size, inExclusiveRange(.14, .4));
    Future<void> expectSharpVideoEdge() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(frame));
      final contrast = await tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
          int redAt(int x) => bytes.getUint8(4 * ((image.height - 45) * image.width + x));
          return (redAt(image.width ~/ 2 - 2) - redAt(image.width ~/ 2 + 2)).abs();
        } finally {
          image.dispose();
        }
      });
      expect(
        contrast,
        greaterThan(100),
        reason: 'The gradient panel should preserve the contrast across the video edge.',
      );
    }

    await expectSharpVideoEdge();
    await drag.moveBy(const Offset(0, 140));
    await tester.pump();
    await expectSharpVideoEdge();
    await drag.up();
    await tester.pumpAndSettle();
    await expectSharpVideoEdge();
  });
}
