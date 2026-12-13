import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/gen/assets.gen.dart';

import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/utils/logging.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class ExerciseVideo extends StatefulWidget {
  const ExerciseVideo({
    super.key,
    required this.videoUrl,
    this.autoplay = false,
    this.isPlaying = true,
    this.isActive = true,
    this.background = false,
    this.technique = false,
    this.imageUrl,
    this.soundEnabled = true,
  });

  final String? videoUrl;
  final bool autoplay;
  final bool isPlaying;
  final bool isActive;
  final bool background, technique;
  final String? imageUrl;
  final bool soundEnabled;

  @override
  State<ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<ExerciseVideo> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _error = false;
  int _requestId = 0;
  File? _fallbackFile;
  bool _usingNetwork = false;
  bool _switchingToFallback = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoplay && widget.videoUrl?.isNotEmpty == true) {
      unawaited(_play());
    }
  }

  @override
  void didUpdateWidget(covariant ExerciseVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _requestId++;
      _fallbackFile = null;
      _usingNetwork = false;
      _switchingToFallback = false;
      _controller?.removeListener(_onVideoChanged);
      _controller?.dispose();
      _controller = null;
      _loading = false;
      _error = false;
      if (widget.autoplay && widget.videoUrl?.isNotEmpty == true) {
        unawaited(_play());
      }
    } else {
      if (!oldWidget.isActive && widget.isActive && _usingNetwork) {
        final url = widget.videoUrl;
        if (url != null && url.isNotEmpty) getIt<ExerciseVideoCache>().cacheCurrent(url);
      }
      if (oldWidget.soundEnabled != widget.soundEnabled && _controller?.value.isInitialized == true) {
        unawaited(_controller!.setVolume(widget.soundEnabled ? 1 : 0));
      }
      if (!widget.autoplay || oldWidget.isPlaying == widget.isPlaying) return;
      final controller = _controller;
      if (controller?.value.isInitialized == true) {
        if (widget.isPlaying) {
          unawaited(controller!.play());
        } else {
          unawaited(controller!.pause());
        }
      }
    }
  }

  Future<void> _play() async {
    final uri = Uri.tryParse(widget.videoUrl ?? '');
    if (uri == null || !uri.hasAuthority || !['http', 'https'].contains(uri.scheme)) {
      setState(() => _error = true);
      return;
    }
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = false;
    });
    final cache = getIt<ExerciseVideoCache>();
    final pending = getIt<ExerciseVideoWarmup>().take(uri.toString());
    if (pending != null) {
      final warmed = await pending;
      if (!mounted || requestId != _requestId) {
        await warmed?.controller.dispose();
        return;
      }
      if (warmed != null) {
        debugLog('Видео: используется подготовленный плеер', 'ExerciseVideo');
        _fallbackFile = warmed.fallbackFile;
        if (warmed.usingNetwork && widget.isActive) cache.cacheCurrent(uri.toString());
        await _startController(warmed.controller, requestId, usingNetwork: warmed.usingNetwork);
        return;
      }
    }
    final cached = await cache.cached(uri.toString());
    if (!mounted || requestId != _requestId) return;
    final fresh = cached != null && cached.validTill.isAfter(DateTime.now());
    debugLog(
      fresh
          ? 'Видео: воспроизведение из кеша'
          : cached == null
          ? 'Видео: кеш отсутствует'
          : 'Видео: кеш устарел',
      'ExerciseVideo',
    );
    _fallbackFile = cached == null ? null : File(cached.file.path);
    if (!fresh && widget.isActive) cache.cacheCurrent(uri.toString());
    await _startController(
      fresh ? VideoPlayerController.file(_fallbackFile!) : VideoPlayerController.networkUrl(uri),
      requestId,
      usingNetwork: !fresh,
    );
  }

  Future<void> _startController(VideoPlayerController controller, int requestId, {required bool usingNetwork}) async {
    _controller = controller;
    _usingNetwork = usingNetwork;
    try {
      if (!controller.value.isInitialized) await controller.initialize();
      if (!mounted || _controller != controller || requestId != _requestId) return;
      await controller.setLooping(true);
      if (!mounted || _controller != controller || requestId != _requestId) return;
      await controller.setVolume(widget.soundEnabled ? 1 : 0);
      if (!mounted || _controller != controller || requestId != _requestId) return;
      controller.addListener(_onVideoChanged);
      if (!widget.autoplay || widget.isPlaying) await controller.play();
    } catch (_) {
      if (mounted && _controller == controller && requestId == _requestId) {
        if (usingNetwork && _fallbackFile != null) {
          await _playFallback(controller, requestId);
        } else {
          setState(() => _error = true);
        }
      }
    } finally {
      if (mounted && _controller == controller) setState(() => _loading = false);
    }
  }

  Future<void> _playFallback(VideoPlayerController previous, int requestId) async {
    if (_switchingToFallback || _fallbackFile == null) return;
    _switchingToFallback = true;
    debugLog('Видео: переход на сохранённую копию', 'ExerciseVideo');
    setState(() {
      _loading = true;
    });
    previous.removeListener(_onVideoChanged);
    _controller = null;
    await previous.dispose();
    if (!mounted || requestId != _requestId) return;
    final cached = await getIt<ExerciseVideoCache>().cached(widget.videoUrl ?? '');
    if (!mounted || requestId != _requestId) return;
    final file = cached == null ? _fallbackFile! : File(cached.file.path);
    await _startController(VideoPlayerController.file(file), requestId, usingNetwork: false);
  }

  void _onVideoChanged() {
    if (!mounted) return;
    final controller = _controller;
    if (controller?.value.hasError == true && _usingNetwork && _fallbackFile != null) {
      unawaited(_playFallback(controller!, _requestId));
      return;
    }
    if (controller?.value.hasError == true) {
      if (!_error) setState(() => _error = true);
    } else if (!widget.background) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _requestId++;
    _controller?.removeListener(_onVideoChanged);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final initialized = controller?.value.isInitialized == true && !_error;
    if (widget.background) {
      if (widget.technique) return Assets.workout.technique.image(fit: BoxFit.cover);
      if (widget.videoUrl?.trim().isNotEmpty != true) {
        final url = widget.imageUrl?.trim() ?? '';
        final empty = ColoredBox(
          color: UiKitTheme.of(context).surface,
          child: Center(child: Text('Video unavailable', style: UiKitTheme.of(context).type.body.secondary)),
        );
        return url.isEmpty
            ? empty
            : Image(image: CachedNetworkImageProvider(url), fit: BoxFit.cover, errorBuilder: (_, _, _) => empty);
      }
      if (_loading) return const _VideoLoading();
      if (_error) {
        return ColoredBox(
          color: UiKitTheme.of(context).surface,
          child: Center(
            child: TextButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Не удалось загрузить видео. Повторить'),
            ),
          ),
        );
      }
      if (!initialized) return ColoredBox(color: UiKitTheme.of(context).surface);
      return ClipRect(
        child: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller!.value.size.width,
              height: controller.value.size.height,
              child: VideoPlayer(controller),
            ),
          ),
        ),
      );
    }
    return AspectRatio(
      aspectRatio: initialized && controller!.value.aspectRatio > 0 ? controller.value.aspectRatio : 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (initialized) VideoPlayer(controller!) else ColoredBox(color: UiKitTheme.of(context).surface),
          if (_loading)
            const _VideoLoading()
          else if (_error)
            Center(
              child: FilledButton.icon(
                onPressed: _retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Не удалось загрузить видео. Повторить'),
              ),
            )
          else if (!_loading && widget.videoUrl?.isNotEmpty == true)
            Center(
              child: IconButton.filled(
                onPressed: () {
                  if (!initialized) {
                    _play();
                  } else if (controller!.value.isPlaying) {
                    controller.pause();
                  } else {
                    controller.play();
                  }
                },
                icon: Icon(initialized && controller!.value.isPlaying ? Icons.pause : Icons.play_arrow, size: 32),
              ),
            ),
          if (initialized)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(controller!, allowScrubbing: true),
            ),
        ],
      ),
    );
  }

  void _retry() {
    _requestId++;
    _switchingToFallback = false;
    _controller?.removeListener(_onVideoChanged);
    _controller?.dispose();
    _controller = null;
    unawaited(_play());
  }
}

class _VideoLoading extends StatelessWidget {
  const _VideoLoading();

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return ColoredBox(
      color: theme.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: theme.accent),
            ),
            const SizedBox(height: 12),
            Text('Видео загружается…', style: theme.text.s14.w400.secondary),
          ],
        ),
      ),
    );
  }
}
