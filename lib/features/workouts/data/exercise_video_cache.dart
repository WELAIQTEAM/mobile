import 'dart:async';

import 'package:fitai/core/utils/logging.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class ExerciseVideoCache {
  ExerciseVideoCache()
    : _manager = CacheManager(
        Config('exerciseVideos', stalePeriod: const Duration(days: 30), maxNrOfCacheObjects: 200),
      );

  final CacheManager _manager;
  String? _currentRequest;
  String? _nextRequest;
  String? _downloading;
  bool _running = false;

  Future<FileInfo?> cached(String url) async {
    try {
      return await _manager.getFileFromCache(url);
    } catch (_) {
      return null;
    }
  }

  void cacheCurrent(String url) {
    if (_downloading == url) return;
    _currentRequest = url;
    if (_nextRequest == url) _nextRequest = null;
    unawaited(_run());
  }

  void prefetch(String? url) {
    _nextRequest = url == _downloading || url == _currentRequest ? null : url;
    unawaited(_run());
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    try {
      while (_currentRequest != null || _nextRequest != null) {
        final url = _currentRequest ?? _nextRequest!;
        if (_currentRequest != null) {
          _currentRequest = null;
        } else {
          _nextRequest = null;
        }
        _downloading = url;
        try {
          debugLog('Видео: проверка или загрузка в кеш', 'ExerciseVideoCache');
          await _manager.getSingleFile(url);
          debugLog('Видео: файл доступен в кеше', 'ExerciseVideoCache');
        } catch (_) {
          debugLog('Видео: не удалось загрузить или обновить кеш', 'ExerciseVideoCache');
          // Caching is optional; playback can still use the network or an older file.
        } finally {
          _downloading = null;
        }
      }
    } finally {
      _running = false;
    }
  }
}
