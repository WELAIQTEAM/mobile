import 'dart:ui' as ui;

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_app_bar.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/features/workouts/workout/workout_finish_sheet.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

class _GlowBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

void main() {
  _GlowBinding();
  testWidgets('Finish confirmation glow fades above and on both sides of the button', (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const frame = Key('confirmation');
    await tester.pumpWidget(
      MaterialApp(
        theme: fitTheme(),
        builder: (_, child) => RepaintBoundary(key: frame, child: child),
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );
    showWorkoutFinishSheet(tester.element(find.byType(Scaffold)), 1);
    await tester.pumpAndSettle();
    final button = tester.getRect(find.widgetWithText(WorkoutActionButton, 'FINISH WORKOUT'));
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(frame));
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        int red(double x, double y) => bytes.getUint8(4 * (y.floor() * image.width + x.floor()));
        for (final direction in [const Offset(0, -1), const Offset(-1, 0), const Offset(1, 0)]) {
          final edge = button.center + Offset(direction.dx * button.width / 2, direction.dy * button.height / 2);
          final near = edge + direction * 3;
          final far = edge + direction * 17;
          expect(red(near.dx, near.dy), greaterThan(red(far.dx, far.dy) + 8), reason: 'Glow at $direction');
        }
      } finally {
        image.dispose();
      }
    });
  });
  for (final video in [false, true]) {
    testWidgets('Finish glow extends above and below the ${video ? 'video' : 'list'} toolbar', (tester) async {
      const frame = Key('frame');
      await tester.pumpWidget(
        MaterialApp(
          theme: fitTheme(),
          home: RepaintBoundary(
            key: frame,
            child: Scaffold(
              backgroundColor: Colors.black,
              body: video
                  ? Padding(
                      padding: const EdgeInsets.only(top: 56),
                      child: WorkoutVideoHeader(
                        elapsed: const Text('18:24'),
                        done: 5,
                        total: 17,
                        segments: const [],
                        onBack: () {},
                        onFinish: () {},
                      ),
                    )
                  : CustomScrollView(
                      slivers: [
                        SliverPersistentHeader(
                          delegate: WorkoutListAppBar(
                            insets: const EdgeInsets.only(top: 44),
                            textScale: TextScaler.noScaling,
                            title: 'Workout',
                            elapsed: const Text('18:24'),
                            completedSets: 5,
                            totalSets: 17,
                            segments: const [],
                            currentIndex: 0,
                            onBack: () {},
                            onFinish: () {},
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final center = tester.getCenter(find.text('FINISH'));
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(frame));
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          final rgba = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
          int red(int x, int y) => rgba.getUint8(4 * (y * image.width + x));
          for (final y in [center.dy.round() - 26, center.dy.round() + 26]) {
            expect(red(center.dx.round(), y), greaterThan(red(center.dx.round() - 90, y) + 8));
          }
        } finally {
          image.dispose();
        }
      });
    });
  }
}
