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
    return SizedBox(
      height: 280,
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: .5,
                colors: [WorkoutColors.accent.withValues(alpha: .15), WorkoutColors.accent.withValues(alpha: 0)],
              ),
            ),
            child: Center(
              child: SizedBox.square(
                dimension: 220,
                child: CustomPaint(
                  painter: _RingPainter(done, total, WorkoutColors.accent, WorkoutColors.white.withValues(alpha: .12)),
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
                                    style: WorkoutText.completionCount,
                                    children: [TextSpan(text: ' /$total', style: WorkoutText.completionTotal)],
                                  ),
                                ),
                                Text('SETS DONE', style: WorkoutText.phaseLabel),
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

class CompletionMetrics extends StatelessWidget {
  const CompletionMetrics({super.key, required this.time, required this.volume, required this.reps});
  final String time;
  final num volume;
  final int reps;
  @override
  Widget build(BuildContext context) {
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
                    child: Text(metric.$1, style: WorkoutText.sectionTitle),
                  ),
                  Text(metric.$2, style: WorkoutText.skippedRounds),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: WorkoutColors.panel,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: WorkoutColors.accent.withValues(alpha: .45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          spacing: 14,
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
                    style: WorkoutText.workoutDay,
                  ),
                  Text(records.first.title, style: WorkoutText.featuredExerciseTitle),
                  Text(
                    [records.first.detail, ...records.skip(1).map((r) => r.title)].join(' · '),
                    style: WorkoutText.caption,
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
            color: _progress ? theme.colors.bgMain : Colors.black.withValues(alpha: .3),
            borderRadius: BorderRadius.circular(16),
          ),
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
              Text(label, style: _progress ? theme.type.overline.secondary : WorkoutText.historyEyebrow),
              for (final (index, muscle) in muscles.take(3).indexed) ...[
                SizedBox(height: _progress ? 8 : 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(muscle.name, style: _progress ? theme.type.body.main : WorkoutText.restCardTitle),
                    ),
                    Text(
                      '${(muscle.fraction * 100).round()}%',
                      style: _progress ? theme.type.caption.secondary : WorkoutText.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: muscle.fraction,
                  minHeight: 4,
                  color: (_progress ? theme.colors.bgAccent : WorkoutColors.accent).withValues(
                    alpha: [1.0, .7, .5][index],
                  ),
                  backgroundColor: _progress ? theme.colors.borderStrong : WorkoutColors.divider,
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
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Count in my stats', style: WorkoutText.restCardTitle),
                  const SizedBox(height: 2),
                  Text('Turn off for a test or unusual session', style: WorkoutText.caption),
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
