import 'dart:async';

import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class ExerciseVideo extends StatefulWidget {
  const ExerciseVideo({
    super.key,
    required this.videoUrl,
    required this.imageUrl,
    this.autoplay = false,
    this.isPlaying = true,
    this.background = false,
  });

  final String? videoUrl;
  final String? imageUrl;
  final bool autoplay;
  final bool isPlaying;
  final bool background;

  @override
  State<ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<ExerciseVideo> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _error = false;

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
      _controller?.removeListener(_onVideoChanged);
      _controller?.dispose();
      _controller = null;
      _loading = false;
      _error = false;
      if (widget.autoplay && widget.videoUrl?.isNotEmpty == true) {
        unawaited(_play());
      }
    } else if (widget.autoplay && oldWidget.isPlaying != widget.isPlaying) {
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
    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      await controller.initialize();
      if (!mounted || _controller != controller) return;
      await controller.setLooping(true);
      if (!mounted || _controller != controller) return;
      controller.addListener(_onVideoChanged);
      if (!widget.autoplay || widget.isPlaying) await controller.play();
    } catch (_) {
      if (mounted && _controller == controller) setState(() => _error = true);
    } finally {
      if (mounted && _controller == controller) setState(() => _loading = false);
    }
  }

  void _onVideoChanged() {
    if (!mounted) return;
    setState(() {
      if (_controller?.value.hasError == true) _error = true;
    });
  }

  @override
  void dispose() {
    _controller?.removeListener(_onVideoChanged);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final initialized = controller?.value.isInitialized == true && !_error;
    if (widget.background) {
      if (!initialized) return FitImage(url: widget.imageUrl, fit: BoxFit.cover);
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
          if (initialized) VideoPlayer(controller!) else FitImage(url: widget.imageUrl, fit: BoxFit.cover),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error)
            Center(
              child: FilledButton.icon(
                onPressed: () {
                  _controller?.removeListener(_onVideoChanged);
                  _controller?.dispose();
                  _controller = null;
                  _play();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Не удалось загрузить видео. Повторить'),
              ),
            )
          else if (widget.videoUrl?.isNotEmpty == true)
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
}
