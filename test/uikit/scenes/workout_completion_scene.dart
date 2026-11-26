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
  @override
  final int done = 15, total = 17, reps = 186;
  @override
  final double volume = 4320;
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

Size completionSize(String scenario) => Size(393, scenario == 'summary' ? 1116 : 852);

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

Future<Widget> completionScene(String back, String front) async {
  await cacheMuscleSceneImages(back, front);
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
      child: Theme(
        data: fitTheme(),
        child: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) => WorkoutCompletionLayout(
              state: _Summary(),
              onClose: () => showWorkoutCompletionLeaveSheet(context),
              onSave: () {},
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
  await tester.tap(find.byTooltip('Close'));
  await tester.pumpAndSettle();
  expect(find.text('LEAVE WITHOUT SAVING?'), findsOneWidget);
}
