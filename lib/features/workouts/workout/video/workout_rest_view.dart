import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_next.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class WorkoutRestView extends StatelessWidget {
  const WorkoutRestView({
    super.key,
    required this.clock,
    required this.next,
    required this.onAdjust,
    required this.onSkip,
    this.retry = false,
  });
  final Widget clock;
  final WorkoutRestNext? next;
  final ValueChanged<int>? onAdjust;
  final VoidCallback? onSkip;
  final bool retry;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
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
                    clock,
                    const SizedBox(height: 16),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        for (final delta in [-15, 15])
                          Material(
                            color: theme.colors.bgControl,
                            shape: StadiumBorder(side: BorderSide(color: theme.colors.borderStrong)),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: onAdjust == null ? null : () => onAdjust!(delta),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10.5),
                                child: Text(delta < 0 ? '−15s' : '+15s', style: theme.type.caption.main),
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
        if (next case final item?)
          SafeArea(
            top: false,
            bottom: false,
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _NextCard(item: item)),
          ),
        if (next == null && !retry) Text('Up next · Finish workout', style: theme.type.overline.accent),
        if (retry) Text('Не удалось завершить тренировку', style: theme.type.body.main),
        UiKitBottomActions(
          child: WorkoutActionButton(
            glowRadius: theme.accentGlow.blurRadius,
            label: retry ? 'Повторить завершение' : 'Skip rest',
            height: 52,
            onPressed: onSkip,
          ),
        ),
      ],
    );
  }
}

class WorkoutRestClock extends StatelessWidget {
  const WorkoutRestClock({super.key, required this.seconds, required this.duration});
  final int seconds, duration;
  static String _time(int value) => '${value ~/ 60}:${(value % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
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
                      child: arc(theme.compactAccentGlow.color, theme.transparent),
                    ),
                    arc(theme.colors.bgAccent, theme.colors.bgControlStrong),
                  ],
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('REST', style: theme.type.overline.secondary),
              Text(_time(seconds), style: theme.type.restCountdown.main),
              Text('of ${_time(duration)}', style: theme.type.caption.secondary),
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
    final theme = UiKitTheme.of(context);
    final images = item.images.take(2).toList(growable: false);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.bgSecondary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colors.borderMain),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 9, right: 16, top: 9, bottom: 9),
          child: Row(
            spacing: 12,
            children: [
              if (images.isNotEmpty)
                SizedBox(
                  width: 44 + (images.length - 1) * 32,
                  height: 44,
                  child: Stack(
                    children: [
                      for (final (i, url) in images.indexed)
                        Positioned(
                          left: i * 32.0,
                          child: Container(
                            width: 44,
                            height: 44,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: theme.colors.bgMain,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: url == null || url.isEmpty
                                  ? Icon(Icons.fitness_center, size: 18, color: theme.colors.textSecondary)
                                  : Image(
                                      image: CachedNetworkImageProvider(url),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          Icon(Icons.fitness_center, size: 18, color: theme.colors.textSecondary),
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
                      style: theme.type.overline.accent,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(item.title, style: theme.type.body.main, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (item.detail.isNotEmpty)
                      Text(
                        item.detail,
                        style: theme.type.caption.secondary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Rest between sets')
Widget workoutRestPreview() => Material(
  child: WorkoutRestView(
    clock: const WorkoutRestClock(seconds: 112, duration: 135),
    next: const WorkoutRestNext('Up next · Set 2 of 3', 'Squat', '72 kg × 10', []),
    onAdjust: (_) {},
    onSkip: () {},
  ),
);
