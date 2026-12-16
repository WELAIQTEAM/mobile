import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'dart:math' as math;
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

// Figma 1996:316. Keep all tracks on one clock, in milliseconds.
class CompletionHeader extends StatefulWidget {
  const CompletionHeader({
    super.key,
    required this.done,
    required this.total,
    required this.eyebrow,
    required this.subtitle,
  });
  final int done, total;
  final String eyebrow, subtitle;

  @override
  State<CompletionHeader> createState() => _CompletionHeaderState();
}

class _CompletionHeaderState extends State<CompletionHeader> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, duration: const Duration(milliseconds: 4100), upperBound: 4100);

  // Only the glow keeps moving after the count settles.
  final _introTime = ValueNotifier<double>(0);
  late final _intro = Animation<double>.fromValueListenable(_introTime);

  @override
  void initState() {
    super.initState();
    _clock.addListener(() => _introTime.value = math.min(_clock.value, 1378.0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = _clock.upperBound;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _introTime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = UiKitTheme.of(context).type;
    Widget line(int start, Widget child) => _reveal(_intro, start, child, distance: 10, travel: 293);
    return RepaintBoundary(
      child: Column(
        children: [
          CompletionRing(done: widget.done, total: widget.total, clock: _intro, glowClock: _clock),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 28),
            child: Column(
              spacing: 4,
              children: [
                if (widget.eyebrow.isNotEmpty)
                  line(780, Text(widget.eyebrow.toUpperCase(), style: type.overline.accent)),
                line(845, Text('WORKOUT COMPLETE', textAlign: TextAlign.center, style: type.h1.main)),
                if (widget.subtitle.isNotEmpty)
                  line(910, Text(widget.subtitle, textAlign: TextAlign.center, style: type.bodySmall.secondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

double _phase(double ms, num start, num end, [Curve curve = Curves.easeOut]) =>
    curve.transform(((ms - start) / (end - start)).clamp(0.0, 1.0));

Widget _reveal(Animation<double> clock, int start, Widget child, {double distance = 6, int travel = 260}) =>
    AnimatedBuilder(
      animation: clock,
      child: child,
      builder: (_, child) => Opacity(
        opacity: _phase(clock.value, start, start + 260),
        child: Transform.translate(
          offset: Offset(0, distance * (1 - _phase(clock.value, start, start + travel))),
          child: child,
        ),
      ),
    );

double _countScale(double ms) {
  double spring(double t) => 1 - math.exp(-7.6657 * t) * (math.cos(6.7605 * t) + 1.1339 * math.sin(6.7605 * t));
  if (ms < 780) return .8 + .2 * spring(_phase(ms, 390, 780, Curves.linear));
  if (ms < 1085) return 1 + .06 * _phase(ms, 988, 1085);
  if (ms < 1378) return 1.06 - .06 * spring(_phase(ms, 1085, 1378, Curves.linear));
  return 1;
}

double _glowScale(double ms) {
  if (ms < 1170) return .7 + .36 * _phase(ms, 195, 1170);
  if (ms < 1950) return 1.06 - .1 * _phase(ms, 1170, 1950, Curves.easeInOut);
  if (ms < 2730) return .96 + .1 * _phase(ms, 1950, 2730, Curves.easeInOut);
  if (ms < 3510) return 1.06 - .1 * _phase(ms, 2730, 3510, Curves.easeInOut);
  return .96 + .04 * _phase(ms, 3510, 4030, Curves.easeInOut);
}

class CompletionRing extends StatelessWidget {
  const CompletionRing({
    super.key,
    required this.done,
    required this.total,
    this.showLabel = true,
    this.glowClock = const AlwaysStoppedAnimation(4100.0),
    this.clock = const AlwaysStoppedAnimation(4100.0),
  });
  final int done, total;
  final bool showLabel;
  final Animation<double> clock, glowClock;

  @override
  Widget build(BuildContext context) {
    final type = UiKitTheme.of(context).type;
    return SizedBox(
      height: 280,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (showLabel)
              AnimatedBuilder(
                animation: glowClock,
                builder: (_, child) => Opacity(
                  opacity: _phase(glowClock.value, 195, 1040),
                  child: Transform.scale(scale: _glowScale(glowClock.value), child: child),
                ),
                child: SizedBox.square(
                  dimension: 280,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          for (final alpha in [.16, .15, .09, 0.0]) WorkoutColors.accent.withValues(alpha: alpha),
                        ],
                        stops: const [0, .40, .68, 1],
                      ),
                    ),
                  ),
                ),
              ),
            SizedBox.square(
              dimension: 220,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _RingPainter(
                    done,
                    total,
                    WorkoutColors.accent,
                    WorkoutColors.white.withValues(alpha: .12),
                    clock,
                  ),
                  child: showLabel
                      ? Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 2,
                              children: [
                                AnimatedBuilder(
                                  animation: clock,
                                  builder: (_, child) => Opacity(
                                    opacity: _phase(clock.value, 390, 650),
                                    child: Transform.scale(scale: _countScale(clock.value), child: child),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    spacing: 4,
                                    children: [
                                      Text('$done', style: WorkoutText.completionCount),
                                      Text('/$total', style: type.h2.secondary),
                                    ],
                                  ),
                                ),
                                _reveal(clock, 585, Text('SETS DONE', style: type.overline.secondary)),
                              ],
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.done, this.total, this.gold, this.track, this.clock) : super(repaint: clock);
  final int done, total;
  final Color gold, track;
  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final ms = clock.value;
    final rect = (Offset.zero & size).deflate(6.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13;
    final background = track.withValues(alpha: track.a * _phase(ms, 98, 325));
    if (total <= 0) {
      canvas.drawOval(rect, paint..color = background);
      return;
    }
    final step = 2 * math.pi / total;
    final gap = math.min(.07, step * .22);
    final rotation = -40 * math.pi / 180 * (1 - _phase(ms, 130, 1040, const Cubic(.16, 1, .3, 1)));
    final completed = done.clamp(0, total);
    // Spread the 15 reference sets over the same window for other counts.
    double opacityFor(int index) {
      final start = 293 + (591 * index / math.max(1, completed - 1)).round();
      return _phase(ms, start, start + 104);
    }

    double angleFor(int index) => -math.pi / 2 + rotation + index * step + gap / 2;
    final glow = completed > 0 ? opacityFor(completed - 1) : 0.0;
    if (glow > 0) {
      canvas.drawArc(
        rect,
        angleFor(completed - 1),
        step - gap,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13
          ..color = gold.withValues(alpha: .35 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    for (var i = 0; i < total; i++) {
      final angle = angleFor(i);
      final opacity = i < completed ? opacityFor(i) : 0.0;
      if (opacity < 1) canvas.drawArc(rect, angle, step - gap, false, paint..color = background);
      if (opacity > 0) canvas.drawArc(rect, angle, step - gap, false, paint..color = gold.withValues(alpha: opacity));
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.done != done || old.total != total || old.gold != gold || old.track != track || old.clock != clock;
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
