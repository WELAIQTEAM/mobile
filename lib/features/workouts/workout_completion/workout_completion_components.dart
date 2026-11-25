import 'dart:math' as math;
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class CompletionRing extends StatelessWidget {
  const CompletionRing({super.key, required this.done, required this.total, this.showLabel = true});
  final int done, total;
  final bool showLabel;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return SizedBox(
      height: 280,
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: .5,
                colors: [theme.accent.withValues(alpha: .15), theme.accent.withValues(alpha: 0)],
              ),
            ),
            child: Center(
              child: SizedBox.square(
                dimension: 220,
                child: CustomPaint(
                  painter: _RingPainter(done, total, theme.accent, theme.glassText.withValues(alpha: .12)),
                  child: showLabel
                      ? Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    text: '$done',
                                    style: theme.text.completionCount,
                                    children: [TextSpan(text: ' /$total', style: theme.text.completionTotal)],
                                  ),
                                ),
                                Text('SETS DONE', style: theme.text.workoutSection),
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _RingPainter extends CustomPainter {
  const _RingPainter(this.done, this.total, this.gold, this.track);
  final int done, total;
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
        -math.pi / 2 + (done - 1) * step + gap / 2,
        step - gap,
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
        paint..color = i < done ? gold : track,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.done != done || old.total != total || old.gold != gold || old.track != track;
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class CompletionMetrics extends StatelessWidget {
  const CompletionMetrics({super.key, required this.time, required this.volume, required this.reps});
  final String time;
  final num volume;
  final int reps;
  @override
  Widget build(BuildContext context) {
    final text = UiKitTheme.of(context).text;
    final value = volume
        .toStringAsFixed(volume == volume.roundToDouble() ? 0 : 1)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return IntrinsicHeight(
      child: Row(
        children: [
          for (final (i, metric) in [(time, 'Time'), (value, 'kg volume'), ('$reps', 'Reps')].indexed) ...[
            if (i > 0) VerticalDivider(width: 1, color: UiKitTheme.of(context).glassDivider),
            Expanded(
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(metric.$1, style: text.compactElapsed),
                  ),
                  Text(metric.$2, style: text.completionMetricCaption),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class CompletionRecords extends StatelessWidget {
  const CompletionRecords({super.key, required this.records});
  final List<CompletionBest> records;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitGradientSurface(
      radius: 24,
      solidRimColor: theme.accent.withValues(alpha: .45),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          spacing: 14,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: theme.accent,
              child: Icon(Icons.emoji_events_outlined, color: theme.onGold, size: 22),
            ),
            Expanded(
              child: Column(
                spacing: 2,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${records.length} PERSONAL BEST${records.length == 1 ? '' : 'S'}',
                    style: theme.text.videoEyebrow,
                  ),
                  Text(records.first.title, style: theme.text.videoDockTitle),
                  Text(
                    [records.first.detail, ...records.skip(1).map((r) => r.title)].join(' · '),
                    style: theme.text.caption,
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class CompletionMuscles extends StatelessWidget {
  const CompletionMuscles({super.key, required this.muscles, this.label = 'TRAINED TODAY'});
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
          decoration: BoxDecoration(color: Colors.black.withValues(alpha: .3), borderRadius: BorderRadius.circular(16)),
          child: Row(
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
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.text.phaseLabel),
              for (final (index, muscle) in muscles.take(3).indexed) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: Text(muscle.name, style: theme.text.completionBody)),
                    Text('${(muscle.fraction * 100).round()}%', style: theme.text.caption),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: muscle.fraction,
                  minHeight: 4,
                  color: theme.accent.withValues(alpha: [1.0, .7, .5][index]),
                  backgroundColor: theme.glassDivider,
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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
                  Text('Count in my stats', style: theme.text.completionBody),
                  const SizedBox(height: 2),
                  Text('Turn off for a test or unusual session', style: theme.text.caption),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: value ? [BoxShadow(color: theme.accent.withValues(alpha: .4), blurRadius: 10)] : [],
              ),
              child: SizedBox(
                width: 51,
                height: 31,
                child: CupertinoSwitch(value: value, onChanged: onChanged, activeTrackColor: theme.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
