import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/reorder_design_scene.dart';
import '../../test/uikit/scenes/reorder_drop_check.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Lift A2, preview the first slot and drop inside superset A', (tester) async {
    final photos = deviceOverviewPhotos();
    final moves = <List<int>>[];
    final scene = reorderDesignScene(
      photos,
      previouslyEdited: true,
      onMoveWithinSuperset: (g, from, to) => moves.add([g, from, to]),
    );
    late TestGesture gesture;
    await captureDesign(
      tester,
      binding,
      scene: Navigator(onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => scene)),
      size: reorderSize,
      scenario: 'drag_inner',
      images: photos.values.toList(),
      prepare: (tester) async {
        final list = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
        final start = list.pixels;
        await tester.dragFrom(tester.getCenter(find.text('Squat hold')), const Offset(0, -70));
        await tester.pumpAndSettle();
        expect(list.pixels, greaterThan(start));
        expect(moves, isEmpty);
        list.jumpTo(start);
        await tester.pumpAndSettle();
        gesture = await tester.startGesture(tester.getCenter(find.text('Goblet squat')));
        await tester.pump(const Duration(milliseconds: 600));
        for (var i = 0; i < 12; i++) {
          await gesture.moveBy(const Offset(0, -6.8));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pumpAndSettle();
      },
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(moves, [
      [1, 1, 0],
    ]);
  });
  testWidgets('Drop handoff stays at the destination', verifyReorderDrops);
}
