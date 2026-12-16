import 'dart:convert';
import 'dart:ui' as ui;
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_leave_sheet.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_page.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Summary implements WorkoutCompletionViewState {
  _Summary(this.scenario);
  final String scenario;
  @override
  final logRows = [
    (title: 'Romanian deadlift', detail: '3 × 10 · 72 kg'),
    (title: 'Goblet squat', detail: '3 × 10 · 60 kg'),
    (title: 'Abductor machine', detail: '1 of 3 sets'),
    for (int i = 0; i < 4; i++) (title: 'Exercise', detail: '2 sets'),
  ];
  @override
  final int done = 15, total = 17;
  @override
  int get reps => scenario == 'leave' ? 186 : 153;
  @override
  double get volume => scenario == 'leave' ? 4320 : 6600;
  @override
  final String time = '52:18', subtitle = 'Legs & glutes · Tue, 10 Dec', eyebrow = 'Week 1 · Session 1 of 3';
  @override
  final bool canSave = true, saving = false, countInStats = true;
  @override
  final muscles = const [
    (id: 1, name: 'Glutes', fraction: .42),
    (id: 2, name: 'Hamstrings', fraction: .31),
    (id: 3, name: 'Quads · Calves', fraction: .27),
  ];
  @override
  final bests = const [
    (title: 'Romanian deadlift · 72 kg × 10', detail: '+4 kg vs last time'),
    (title: 'Goblet squat +2 kg', detail: ''),
  ];
}

Size completionSize(String scenario) => Size(393, scenario == 'summary' ? 1331 : 852);

Future<void> cacheMuscleSceneImages(String back, String front) async {
  final images = muscleImagesForIds([1, 2]);
  for (final (i, data) in [back, front].indexed) {
    final codec = await ui.instantiateImageCodec(base64Decode(data));
    final frame = await codec.getNextFrame();
    codec.dispose();
    PaintingBinding.instance.imageCache.putIfAbsent(
      images[i],
      () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: frame.image))),
    );
  }
}

Future<Widget> completionScene(String back, String front, String scenario, {bool animate = false}) async {
  await cacheMuscleSceneImages(back, front);
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: !animate, padding: const EdgeInsets.only(top: 44, bottom: 34)),
      child: Theme(
        data: fitTheme(),
        child: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) => WorkoutCompletionLayout(
              state: _Summary(scenario),
              onDiscard: () => showWorkoutCompletionLeaveSheet(context, 'Legs & glutes'),
              onClose: () {},
              onReview: () {},
              onCountChanged: (_) {},
              onShare: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> openCompletionLeave(WidgetTester tester) async {
  final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
  list.position.jumpTo(list.position.maxScrollExtent);
  await tester.pumpAndSettle();
  await tester.tap(find.text('DISCARD WORKOUT'));
  await tester.pumpAndSettle();
  expect(find.text('DISCARD WORKOUT?'), findsOneWidget);
}
