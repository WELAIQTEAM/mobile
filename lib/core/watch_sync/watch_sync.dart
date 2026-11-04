import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'watch_sync.g.dart';
import 'workout_watch_mapper.dart';

/// Sends messages to the companion watch through the platform implementation.
class WatchSync {
  WatchSync({WatchSyncHostApi? api}) : _api = api ?? WatchSyncHostApi();

  final WatchSyncHostApi _api;

  Future<void> startWorkout(Workout workout) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _api.startWorkout(WorkoutWatchMapper.map(workout));
    } on PlatformException catch (error) {
      debugPrint('Watch workout handoff failed: ${error.code}');
    } on MissingPluginException {
      debugPrint('Watch workout handoff is unavailable.');
    }
  }

  Future<void> sendHelloWorld() => _api.sendMessage('Hello world');
}
