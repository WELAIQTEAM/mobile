import 'dart:io';

import 'package:fitai/features/workouts/workout/video/workout_rest_view.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/uikit/uikit.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

// The host test renderer has no iOS window. Draw only the native symbols
// using the alpha mask from the same status bar as the 518:6249 scene.
final workoutStatusSymbols = MemoryImage(File('test/uikit/fixtures/workout_status_symbols.png').readAsBytesSync());

class WorkoutScreenChrome extends StatelessWidget {
  const WorkoutScreenChrome({
    super.key,
    required this.child,
    this.darkStatus = false,
    this.showStatus = true,
    this.showHomeIndicator = true,
  });

  final Widget child;
  final bool darkStatus, showStatus, showHomeIndicator;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      if (showStatus)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 44,
          child: IgnorePointer(
            child: Image(image: workoutStatusSymbols, color: darkStatus ? Colors.black : Colors.white),
          ),
        ),
      if (showHomeIndicator)
        Positioned(
          bottom: 7,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 134,
              height: 5,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3)),
            ),
          ),
        ),
    ],
  );
}

// Replace the paints of the same glass surfaces flattened in the Figma
// duplicate. Images, media fades, selection fills and editable values stay live.
Future<void> flattenWorkoutCapture(WidgetTester tester, {bool compactHeader = false}) async {
  const flat = Color(0xff18150f);
  List<String> contentGeometry() {
    final content = find.byWidgetPredicate((w) => w is Text || w is Image || w is Icon || w is UiKitButton);
    return [
      for (final element in content.evaluate())
        if (element.renderObject case final RenderBox box when box.hasSize)
          '${element.widget is Text ? (element.widget as Text).data : element.widget.runtimeType} '
              '${box.localToGlobal(Offset.zero)} ${box.size}',
    ]..sort();
  }

  final before = contentGeometry();
  for (final element in find.byType(UiKitGradientSurface).evaluate()) {
    final surface = find.byElementPredicate((e) => e == element);
    final blur = find.descendant(of: surface, matching: find.byType(BackdropFilter)).first;
    tester.renderObject<RenderBackdropFilter>(blur).enabled = false;
    final paint = find.descendant(of: blur, matching: find.byType(CustomPaint)).first;
    tester.renderObject<RenderCustomPaint>(paint).painter = const _FlatFill();
  }

  for (final element in find.byType(UiKitBottomSheetSurface).evaluate()) {
    final owner = find.byElementPredicate((e) => e == element);
    final blur = find.descendant(of: owner, matching: find.byType(BackdropFilter)).first;
    tester.renderObject<RenderBackdropFilter>(blur).enabled = false;
    final surface = find.descendant(of: owner, matching: find.byType(DecoratedBox)).first;
    tester.renderObject<RenderDecoratedBox>(surface).decoration = const BoxDecoration();
    final rim = find.descendant(of: blur, matching: find.byType(CustomPaint)).first;
    tester.renderObject<RenderCustomPaint>(rim).foregroundPainter = null;
    final ink = find.descendant(of: rim, matching: find.byType(Ink)).first.evaluate().single;
    final child = (ink.widget as Ink).child;
    // The existing Material paints the fill under the original padding/children.
    tester.binding.buildOwner!.buildScope(ink, () => ink.update(Ink(color: flat, child: child)));
  }
  for (final element in find.byType(WorkoutVideoModeSelector).evaluate()) {
    final owner = find.byElementPredicate((e) => e == element);
    final blur = find.descendant(of: owner, matching: find.byType(BackdropFilter)).first;
    tester.renderObject<RenderBackdropFilter>(blur).enabled = false;
    final material = find.descendant(of: blur, matching: find.byType(Material)).first.evaluate().single;
    final child = (material.widget as Material).child;
    tester.binding.buildOwner!.buildScope(
      material,
      () => material.update(Material(color: flat, shape: const StadiumBorder(), child: child)),
    );
  }
  for (final element in find.byType(WorkoutRestView).evaluate()) {
    final owner = find.byElementPredicate((e) => e == element);
    final card = find.descendant(of: owner, matching: find.byType(BackdropFilter));
    for (final e in card.evaluate()) {
      final blur = find.byElementPredicate((c) => c == e);
      tester.renderObject<RenderBackdropFilter>(blur).enabled = false;
      final decoration = find.descendant(of: blur, matching: find.byType(DecoratedBox)).first;
      final box = tester.renderObject<RenderDecoratedBox>(decoration);
      box.decoration = BoxDecoration(color: flat, borderRadius: (box.decoration as BoxDecoration).borderRadius);
    }
  }
  if (compactHeader) {
    final header = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          ((w.decoration as BoxDecoration).gradient as LinearGradient?)?.transform is UiKitSurfaceGradientTransform &&
          (w.decoration as BoxDecoration).boxShadow?.isNotEmpty == true,
    );
    final box = tester.renderObject<RenderDecoratedBox>(header.first);
    box.decoration = BoxDecoration(
      color: const Color(0xffcba977),
      borderRadius: (box.decoration as BoxDecoration).borderRadius,
    );
  }
  await tester.pump();
  expect(contentGeometry(), before, reason: 'Flat paint changed text, icon, image or control geometry');
}

class _FlatFill extends CustomPainter {
  const _FlatFill();
  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xff18150f));
  @override
  bool shouldRepaint(_FlatFill oldDelegate) => false;
}
