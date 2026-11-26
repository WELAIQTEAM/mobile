import 'dart:ui';
import 'package:fitai/uikit/components/blur/ui_kit_bounded_blur.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_next.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class WorkoutRestView extends StatelessWidget {
  const WorkoutRestView({
    super.key,
    required this.seconds,
    required this.duration,
    required this.next,
    required this.onAdjust,
    required this.onSkip,
    this.retry = false,
  });
  final int seconds, duration;
  final WorkoutRestNext? next;
  final ValueChanged<int>? onAdjust;
  final VoidCallback? onSkip;
  final bool retry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _RestClock(seconds: seconds, duration: duration),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        for (final delta in [-15, 15])
                          Material(
                            color: WorkoutColors.white.withValues(alpha: .08),
                            shape: StadiumBorder(side: BorderSide(color: WorkoutColors.white.withValues(alpha: .14))),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: onAdjust == null ? null : () => onAdjust!(delta),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 10.5),
                                child: Text(delta < 0 ? '−15s' : '+15s', style: WorkoutText.pillLabel),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (next case final item?) _NextCard(item: item),
        if (next == null && !retry) Text('Up next · Finish workout', style: WorkoutText.supersetLabel),
        if (retry) Text('Не удалось завершить тренировку', style: WorkoutText.featuredExerciseTitle),
        const SizedBox(height: 12),
        WorkoutActionButton(
          glowRadius: 16,
          labelStyle: WorkoutText.restSkip,
          label: retry ? 'Повторить завершение' : 'Skip rest',
          height: 52,
          onPressed: onSkip,
        ),
      ],
    );
  }
}

class _RestClock extends StatelessWidget {
  const _RestClock({required this.seconds, required this.duration});
  final int seconds, duration;
  static String _time(int value) => '${value ~/ 60}:${(value % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final fraction = duration <= 0 ? 1.0 : (1 - seconds / duration).clamp(0.0, 1.0);
    Widget arc(Color color, Color track) => CircularProgressIndicator(
      value: fraction,
      strokeWidth: 8,
      strokeAlign: 0,
      strokeCap: StrokeCap.butt,
      trackGap: 0,
      color: color,
      backgroundColor: track,
    );
    return SizedBox.square(
      dimension: 232,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ExcludeSemantics(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                      child: arc(WorkoutColors.accent.withValues(alpha: .4), Colors.transparent),
                    ),
                    arc(WorkoutColors.accent, WorkoutColors.white.withValues(alpha: .12)),
                  ],
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('REST', style: WorkoutText.restSection),
              Text(_time(seconds), style: WorkoutText.restCountdown),
              Text('of ${_time(duration)}', style: WorkoutText.restCaption),
            ],
          ),
        ],
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard({required this.item});
  final WorkoutRestNext item;
  @override
  Widget build(BuildContext context) {
    final images = item.images.take(2).toList(growable: false);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: UiKitBoundedBlur(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: WorkoutColors.restSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: WorkoutColors.white.withValues(alpha: .12)),
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: 11, right: 17, top: 11, bottom: 11),
            child: Row(
              spacing: 12,
              children: [
                if (images.isNotEmpty)
                  SizedBox(
                    width: 44 + (images.length - 1) * 30,
                    height: 44,
                    child: Stack(
                      children: [
                        for (final (i, url) in images.indexed)
                          Positioned(
                            left: i * 30.0,
                            child: Container(
                              width: 44,
                              height: 44,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: WorkoutColors.header,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: url == null || url.isEmpty
                                    ? Icon(Icons.fitness_center, size: 18, color: WorkoutColors.restMuted)
                                    : Image(
                                        image: CachedNetworkImageProvider(url),
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) =>
                                            Icon(Icons.fitness_center, size: 18, color: WorkoutColors.restMuted),
                                      ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      Text(
                        item.label.toUpperCase(),
                        style: WorkoutText.supersetLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(item.title, style: WorkoutText.restCardTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                      if (item.detail.isNotEmpty)
                        Text(item.detail, style: WorkoutText.restCaption, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Rest between sets')
Widget workoutRestPreview() => Material(
  child: WorkoutRestView(
    seconds: 112,
    duration: 135,
    next: const WorkoutRestNext('Up next · Set 2 of 3', 'Squat', '72 kg × 10', []),
    onAdjust: (_) {},
    onSkip: () {},
  ),
);
