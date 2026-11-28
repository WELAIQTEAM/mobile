import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/active_workout_scene.dart';
import '../../test/uikit/scenes/video_capture_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void captureVideoScenario(String scenario) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture $scenario on the device compositor', (tester) async {
    final still = MemoryImage(base64Decode(const String.fromEnvironment('videoFrame')));
    installStillVideo(still);
    final journal = scenario.startsWith('video_journal');
    final exerciseMenu = scenario.startsWith('journal_');
    final finish = scenario.startsWith('finish_');
    final note = scenario.startsWith('note_');
    final mode = note
        ? (scenario == 'note_saved' ? WorkoutSceneMode.noteSaved : WorkoutSceneMode.noteEditor)
        : finish
        ? (scenario == 'finish_list' ? WorkoutSceneMode.finishList : WorkoutSceneMode.finishVideo)
        : exerciseMenu
        ? WorkoutSceneMode.journalActions
        : journal
        ? WorkoutSceneMode.journal
        : scenario == 'workout_rest'
        ? WorkoutSceneMode.rest
        : scenario == 'video_actions'
        ? WorkoutSceneMode.settings
        : WorkoutSceneMode.video;
    await captureDesign(
      tester,
      binding,
      scene: await activeWorkoutScene(deviceOverviewPhotos(), mode: mode),
      size: Size(393, scenario == 'video_journal' ? 1116 : 852),
      scenario: scenario,
      images: [still],
      prepareAtBottom: scenario == 'video_journal',
      prepare: note
          ? (tester) => openWorkoutNote(tester, scenario)
          : finish
          ? (tester) => openFinishConfirmation(tester, list: scenario == 'finish_list')
          : exerciseMenu
          ? (tester) => openJournalExercise(tester)
          : scenario == 'video_actions'
          ? openVideoSettings
          : journal
          ? (tester) => openVideoJournal(tester, scrolled: scenario == 'video_journal_scrolled')
          : null,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
