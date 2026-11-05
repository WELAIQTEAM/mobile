import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:fitai/core/logging/app_logger.dart';

import 'watch_sync.g.dart';
import 'workout_watch_mapper.dart';

/// Sends messages to the companion watch through the platform implementation.
class WatchSync {
  WatchSync(this._logger, {WatchSyncHostApi? api}) : _api = api ?? WatchSyncHostApi();

  final AppLogger _logger;
  final WatchSyncHostApi _api;

  Future<void> startWorkout(Workout workout) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _logger.info('Workout sync: синхронизация доступна только на Android.');
      return;
    }
    try {
      _logger.info('Workout sync: отправка тренировки в Android Data Layer.');
      await _api.startWorkout(WorkoutWatchMapper.map(workout));
      _logger.info('Workout sync: Android Data Layer принял тренировку для синхронизации.');
    } on PlatformException catch (error, stackTrace) {
      _logger.error(
        'Workout sync: ошибка передачи в Android Data Layer (${error.code}).',
        error: error,
        stackTrace: stackTrace,
      );
    } on MissingPluginException catch (error, stackTrace) {
      _logger.error('Workout sync: Android-канал недоступен.', error: error, stackTrace: stackTrace);
    }
  }
}
