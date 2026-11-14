import 'dart:async';
import 'dart:io';

import 'package:fitai/core/utils/logging.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:video_player/video_player.dart';

class WarmedExerciseVideo {
  const WarmedExerciseVideo(this.controller, this.usingNetwork, this.fallbackFile);

  final VideoPlayerController controller;
  final bool usingNetwork;
  final File? fallbackFile;
}

class ExerciseVideoWarmup {
  ExerciseVideoWarmup(this._cache);

  final ExerciseVideoCache _cache;
  final Map<String, Future<WarmedExerciseVideo?>> _pending = {};
  Timer? _expiry;

  void warm(List<String?> urls) {
    _expiry?.cancel();
    final wanted = <String, Uri>{};
    for (final url in urls) {
      final uri = Uri.tryParse(url ?? '');
      if (uri == null || !uri.hasAuthority || !['http', 'https'].contains(uri.scheme)) continue;
      wanted[uri.toString()] = uri;
    }
    for (final key in _pending.keys.where((key) => !wanted.containsKey(key)).toList()) {
      _disposeWhenReady(_pending.remove(key)!);
    }
    for (final entry in wanted.entries) {
      if (_pending.containsKey(entry.key)) continue;
      final future = _prepare(entry.value);
      _pending[entry.key] = future;
      unawaited(future.then<void>((video) {
        if (video == null && identical(_pending[entry.key], future)) _pending.remove(entry.key);
      }));
    }
    if (_pending.isNotEmpty) _expiry = Timer(const Duration(seconds: 30), clear);
  }

  Future<WarmedExerciseVideo?>? take(String url) {
    final result = _pending.remove(url);
    if (_pending.isEmpty) _expiry?.cancel();
    return result;
  }

  void clear() {
    _expiry?.cancel();
    final pending = _pending.values.toList();
    _pending.clear();
    for (final future in pending) {
      _disposeWhenReady(future);
    }
  }

  void _disposeWhenReady(Future<WarmedExerciseVideo?> future) {
    unawaited(future.then<void>((video) async {
      if (video != null) await video.controller.dispose();
    }));
  }

  Future<WarmedExerciseVideo?> _prepare(Uri uri) async {
    final cached = await _cache.cached(uri.toString());
    final fresh = cached != null && cached.validTill.isAfter(DateTime.now());
    final fallback = cached == null ? null : File(cached.file.path);
    VideoPlayerController? controller;
    try {
      controller = fresh ? VideoPlayerController.file(fallback!) : VideoPlayerController.networkUrl(uri);
      await controller.initialize().timeout(const Duration(seconds: 15));
      await controller.setLooping(true);
      debugLog('Видео: плеер подготовлен', 'ExerciseVideoWarmup');
      return WarmedExerciseVideo(controller, !fresh, fallback);
    } catch (_) {
      await controller?.dispose();
      debugLog('Видео: не удалось подготовить плеер', 'ExerciseVideoWarmup');
      return null;
    }
  }
}
