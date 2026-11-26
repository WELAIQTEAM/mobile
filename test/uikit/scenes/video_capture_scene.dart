import 'active_workout_scene.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart' show FileInfo;
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class _StillVideo extends VideoPlayerPlatform {
  _StillVideo(this.image);
  final ImageProvider image;
  int nextPlayer = 0;
  @override
  Future<void> init() async {}
  @override
  Future<int> createWithOptions(VideoCreationOptions options) async => ++nextPlayer;
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 10),
      size: const Size(393, 852),
    ),
  );
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Widget buildViewWithOptions(VideoViewOptions options) => Image(image: image, fit: BoxFit.cover);
}

class _Cache extends Fake implements ExerciseVideoCache {
  @override
  Future<FileInfo?> cached(String url) async => null;
  @override
  void cacheCurrent(String url) {}
}

void installStillVideo(ImageProvider still) {
  final platform = VideoPlayerPlatform.instance;
  VideoPlayerPlatform.instance = _StillVideo(still);
  final cache = _Cache();
  getIt.registerSingleton<ExerciseVideoCache>(cache);
  getIt.registerSingleton<ExerciseVideoWarmup>(ExerciseVideoWarmup(cache));
  addTearDown(() async {
    await getIt.unregister<ExerciseVideoWarmup>();
    await getIt.unregister<ExerciseVideoCache>();
    VideoPlayerPlatform.instance = platform;
  });
}

Future<void> openVideoJournal(WidgetTester tester, {bool scrolled = false}) async {
  await tester.tap(find.text('Tap to open log'));
  await tester.pumpAndSettle();
  expect(find.text('WORKOUT LOG'), findsOneWidget);
  if (scrolled) {
    final scroll = tester
        .state<ScrollableState>(
          find.descendant(of: find.byType(DraggableScrollableSheet), matching: find.byType(Scrollable)).first,
        )
        .position;
    scroll.jumpTo(915);
    await tester.pumpAndSettle();
    expect(find.text('Squat hold').hitTestable(), findsOneWidget);
  }
}

Future<void> openVideoSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Workout settings'));
  await tester.pumpAndSettle();
  expect(find.text('WORKOUT SETTINGS'), findsOneWidget);
}

Future<void> openJournalExercise(WidgetTester tester, {required bool expanded}) async {
  await openVideoJournal(tester);
  await tester.tap(
    find.descendant(of: find.byKey(const ValueKey('deadlift')), matching: find.byTooltip('Exercise actions')).first,
  );
  await tester.pumpAndSettle();
  expect(find.text('See all sessions'), findsOneWidget);
  if (expanded) {
    await tester.tap(find.text('See all sessions'));
    await tester.pumpAndSettle();
    expect(find.text('ALL SESSIONS · 5'), findsOneWidget);
  }
}

Future<void> openFinishConfirmation(WidgetTester tester, {required bool list}) async {
  if (list) await scrollWorkout(tester);
  await tester.tap(find.text('FINISH').hitTestable());
  await tester.pumpAndSettle();
  expect(find.text('2 SETS NOT LOGGED'), findsOneWidget);
}

Future<void> openWorkoutNote(WidgetTester tester, String scenario) async {
  await openVideoJournal(tester);
  if (scenario == 'note_saved') {
    final scroll = tester
        .state<ScrollableState>(
          find.descendant(of: find.byType(DraggableScrollableSheet), matching: find.byType(Scrollable)).first,
        )
        .position;
    final rect = tester.getRect(find.byKey(const ValueKey('deadlift')).last);
    scroll.jumpTo(scroll.pixels + rect.top - 97);
  } else {
    await tester.tap(
      find.descendant(of: find.byKey(const ValueKey('deadlift')), matching: find.text('Add a note')).first,
    );
    await tester.pumpAndSettle();
    if (scenario == 'note_filled') {
      tester
          .state<EditableTextState>(find.byType(EditableText).last)
          .updateEditingValue(const TextEditingValue(text: 'Keep back flat, bar close to legs. Straps after set 2.'));
    }
  }
  await tester.pumpAndSettle();
}
