import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'dart:math' as math;
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class CompletionRing extends StatelessWidget {
  const CompletionRing({super.key, required this.done, required this.total, this.showLabel = true});
  final int done, total;
  final bool showLabel;
  @override
  Widget build(BuildContext context) {
    final type = UiKitTheme.of(context).type;
    return SizedBox(
      height: 280,
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: showLabel
                  ? RadialGradient(
                      radius: .5,
                      colors: [
                        WorkoutColors.accent.withValues(alpha: .16),
                        WorkoutColors.accent.withValues(alpha: .15),
                        WorkoutColors.accent.withValues(alpha: .09),
                        WorkoutColors.accent.withValues(alpha: 0),
                      ],
                      stops: const [0, .40, .68, 1],
                    )
                  : null,
            ),
            child: Center(
              child: SizedBox.square(
                dimension: 220,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(
                    begin: showLabel && !MediaQuery.disableAnimationsOf(context) ? 0.0 : done.toDouble(),
                    end: done.toDouble(),
                  ),
                  duration: showLabel && !MediaQuery.disableAnimationsOf(context)
                      ? const Duration(milliseconds: 750)
                      : Duration.zero,
                  curve: Curves.easeOutCubic,
                  builder: (_, progress, label) => CustomPaint(
                    painter: _RingPainter(
                      progress,
                      total,
                      WorkoutColors.accent,
                      WorkoutColors.white.withValues(alpha: .12),
                    ),
                    child: label,
                  ),
                  child: showLabel
                      ? Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 2,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  spacing: 4,
                                  children: [
                                    Text('$done', style: WorkoutText.completionCount),
                                    Text('/$total', style: type.h2.secondary),
                                  ],
                                ),
                                Text('SETS DONE', style: type.overline.secondary),
                              ],
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.done, this.total, this.gold, this.track);
  final double done;
  final int total;
  final Color gold, track;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(6.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13;
    if (total == 0) {
      canvas.drawOval(rect, paint..color = track);
      return;
    }
    final step = 2 * math.pi / total;
    final gap = math.min(.07, step * .22);
    if (done > 0 && done <= total) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + (done.ceil() - 1) * step + gap / 2,
        (step - gap) * (done - done.ceil() + 1),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13
          ..color = gold.withValues(alpha: .35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    for (var i = 0; i < total; i++) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + i * step + gap / 2,
        step - gap,
        false,
        paint..color = i + 1 <= done ? gold : track,
      );
      if (i < done && done < i + 1) {
        canvas.drawArc(rect, -math.pi / 2 + i * step + gap / 2, (step - gap) * (done - i), false, paint..color = gold);
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.done != done || old.total != total || old.gold != gold || old.track != track;
}

class CompletionMetrics extends StatelessWidget {
  const CompletionMetrics({super.key, required this.time, required this.volume, required this.reps});
  final String time;
  final num volume;
  final int reps;
  @override
  Widget build(BuildContext context) {
    final type = UiKitTheme.of(context).type;
    final value = volume
        .toStringAsFixed(volume == volume.roundToDouble() ? 0 : 1)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return IntrinsicHeight(
      child: Row(
        children: [
          for (final (i, metric) in [(time, 'Time'), (value, 'kg volume'), ('$reps', 'Reps')].indexed) ...[
            if (i > 0) VerticalDivider(width: 1, color: WorkoutColors.divider),
            Expanded(
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(metric.$1, style: type.h2.main),
                  ),
                  Text(metric.$2, style: type.finePrint.secondary),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CompletionRecords extends StatelessWidget {
  const CompletionRecords({super.key, required this.records});
  final List<CompletionBest> records;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitGradientSurface(
      radius: 20,
      blur: false,
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          spacing: 12,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: WorkoutColors.accent,
              child: Icon(Icons.emoji_events_outlined, color: WorkoutColors.black, size: 22),
            ),
            Expanded(
              child: Column(
                spacing: 2,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${records.length} PERSONAL BEST${records.length == 1 ? '' : 'S'}',
                    style: theme.type.overline.accent,
                  ),
                  Text(records.first.title, style: theme.type.body.main),
                  Text(
                    [records.first.detail, ...records.skip(1).map((r) => r.title)].join(' · '),
                    style: theme.type.caption.secondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CompletionMuscles extends StatelessWidget {
  const CompletionMuscles({super.key, required this.muscles, this.label = 'TRAINED TODAY'}) : _progress = false;
  const CompletionMuscles.progress({super.key, required this.muscles})
    : label = 'SHARE OF TOTAL VOLUME',
      _progress = true;
  final bool _progress;
  final String label;
  final List<CompletionMuscle> muscles;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final images = muscleImagesForIds(muscles.take(2).map((m) => m.id));
    return Row(
      spacing: 16,
      children: [
        Container(
          width: 96,
          height: 112,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: _progress ? theme.colors.bgMain : theme.colors.bgOverlay,
            borderRadius: BorderRadius.circular(_progress ? 16 : 12),
          ),
          child: _progress
              ? Row(
                  children: [
                    for (final image in images)
                      Expanded(
                        child: Image(
                          image: image,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                  ],
                )
              : Stack(
                  alignment: Alignment.center,
                  children: [
                    for (final (i, image) in images.indexed)
                      Transform.translate(
                        offset: Offset(images.length == 1 ? 0 : (i == 0 ? -22 : 22), 0),
                        child: Image(
                          image: image,
                          width: 56,
                          height: 91,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                  ],
                ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.type.overline.secondary),
              for (final (index, muscle) in muscles.take(3).indexed) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(muscle.name, style: theme.type.body.main),
                    ),
                    Text(
                      '${(muscle.fraction * 100).round()}%',
                      style: theme.type.caption.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: muscle.fraction,
                  minHeight: 4,
                  color: _progress
                      ? theme.colors.bgAccent.withValues(alpha: [1.0, .7, .5][index])
                      : index == 2
                      ? theme.colors.bgAccentSubtle
                      : theme.colors.bgAccent,
                  backgroundColor: _progress ? theme.colors.borderStrong : theme.colors.bgControlStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'Workout completion metrics')
Widget completionPreview() => const Material(
  child: Column(
    children: [
      CompletionRing(done: 15, total: 17),
      CompletionMetrics(time: '52:18', volume: 4320, reps: 186),
    ],
  ),
);

class CompletionStatsToggle extends StatelessWidget {
  const CompletionStatsToggle({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Count in my stats', style: theme.type.body.main),
                  const SizedBox(height: 2),
                  Text('Turn off for a test or unusual session', style: theme.type.caption.secondary),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: value ? [BoxShadow(color: WorkoutColors.accent.withValues(alpha: .4), blurRadius: 10)] : [],
              ),
              child: SizedBox(
                width: 51,
                height: 31,
                child: CupertinoSwitch(value: value, onChanged: onChanged, activeTrackColor: WorkoutColors.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
