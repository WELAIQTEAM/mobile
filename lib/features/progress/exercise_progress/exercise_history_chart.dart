import 'dart:math' as math;
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/progress/progress_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class ExerciseHistoryChart extends StatelessWidget {
  const ExerciseHistoryChart({super.key, required this.exercise, this.reps});
  final ExerciseProgress exercise;
  final int? reps;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), points = exercise.chart;
    final unit = exercise.metric.unit;
    final latest = exercise.lastValue ?? points.last.value;
    final first = exercise.firstValue ?? points.first.value;
    final change = exercise.change?.absolute ?? latest - first;
    String date(int i) => journalEditorDate(DateTime.fromMillisecondsSinceEpoch(points[i].atMs), weekday: false);
    final values = points.map((p) => p.value).toList();
    final low = values.reduce(math.min), high = values.reduce(math.max);
    final step = math.max(1, ((high - low) / 2).ceil());
    final bottom = math.max(0.0, (low - step * 2 / 3).floorToDouble());
    final top = bottom + 3 * step;
    final labels = [
      for (var i = 0; i < math.min(5, points.length); i++)
        date(points.length == 1 ? 0 : (i * (points.length - 1) / (math.min(5, points.length) - 1)).round()),
    ];
    return ProgressPanel(
      child: Padding(
        padding: const EdgeInsets.only(left: 17, right: 17, top: 17, bottom: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              unit == 'kg' ? 'BEST SET · WORKING WEIGHT' : 'BEST SET · ${unit.toUpperCase()}',
              style: t.type.overline.secondary,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        text: journalMetricNumber(latest),
                        style: t.type.progressHero.main,
                        children: [TextSpan(text: ' ${unit.toUpperCase()}', style: t.type.h4.secondary)],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (points.length > 1)
                  _Tag(
                    '${journalMetricNumber(change.abs())} ${unit.toUpperCase()}',
                    change,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              [
                if (reps != null && unit == 'kg') '× $reps reps',
                if (points.length > 1)
                  '${change < 0
                      ? 'down from'
                      : change > 0
                      ? 'up from'
                      : 'unchanged from'} ${journalMetricNumber(first)} $unit on ${date(0)}',
              ].join(' · '),
              style: t.type.caption.secondary,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 150,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    top: 19,
                    child: Row(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 3; i >= 0; i--)
                              Text(journalMetricNumber(bottom + i * step), style: t.type.caption.secondary),
                          ],
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _Trend(
                              values,
                              bottom,
                              top,
                              t.colors.bgAccent,
                              t.chartPeak,
                              t.colors.borderStrong,
                              t.colors.textOnAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: values.length == 1 ? Alignment.topCenter : Alignment.topRight,
                    child: Transform.translate(
                      offset: Offset(
                        values.length == 1 ? 0 : 16,
                        (19 + 6.5 + 118 * (top - values.last) / (top - bottom) - 35).clamp(0, 118).toDouble(),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: t.colors.bgAccent,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [t.compactAccentGlow],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Text(
                            '${journalMetricNumber(points.last.value)} ${unit.toUpperCase()}',
                            style: t.type.h4.onAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final (i, label) in labels.indexed)
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: i == labels.length - 1 ? t.type.caption.main : t.type.caption.secondary,
                        ),
                      ),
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

class _Tag extends StatelessWidget {
  const _Tag(this.text, this.change);
  final double change;
  final String text;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: t.colors.bgAccentSubtle,
        border: Border.all(color: t.colors.borderAccent),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            change < 0
                ? Icons.arrow_drop_down
                : change > 0
                ? Icons.arrow_drop_up
                : Icons.remove,
            color: t.colors.bgAccent,
            size: 16,
          ),
          Text(text, style: t.type.overline.accent),
        ],
      ),
    );
  }
}

class _Trend extends CustomPainter {
  _Trend(this.values, this.min, this.max, this.gold, this.light, this.grid, this.dot);
  final List<double> values;
  final double min, max;
  final Color gold, light, grid, dot;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final guide = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = 6.5 + (h - 13) * i / 3;
      for (double x = 0; x < w - 12; x += 6) {
        canvas.drawLine(Offset(x, y), Offset(x + 2, y), guide);
      }
    }
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          values.length == 1 ? w / 2 : 8 + (w - 28) * i / (values.length - 1),
          h - 6.5 - (h - 13) * (values[i] - min) / (max - min),
        ),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1],
          b = points[i],
          previous = points[math.max(0, i - 2)],
          next = points[math.min(points.length - 1, i + 1)];
      path.cubicTo(
        a.dx + (b.dx - previous.dx) / 6,
        (a.dy + (b.dy - previous.dy) / 6).clamp(math.min(a.dy, b.dy), math.max(a.dy, b.dy)),
        b.dx - (next.dx - a.dx) / 6,
        (b.dy - (next.dy - a.dy) / 6).clamp(math.min(a.dy, b.dy), math.max(a.dy, b.dy)),
        b.dx,
        b.dy,
      );
    }
    final area = Path.from(path)
      ..lineTo(points.last.dx, h - 6.5)
      ..lineTo(points.first.dx, h - 6.5)
      ..close();
    final bounds = Offset.zero & size;
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [gold.withValues(alpha: .38), gold.withValues(alpha: .08), gold.withValues(alpha: 0)],
          stops: const [0, .6, 1],
        ).createShader(area.getBounds()),
    );
    for (final point in points) {
      canvas.drawLine(
        point,
        Offset(point.dx, h - 6.5),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [gold.withValues(alpha: .45), gold.withValues(alpha: 0)],
          ).createShader(Rect.fromPoints(point, Offset(point.dx + 1, h))),
      );
    }
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..shader = LinearGradient(colors: [gold.withValues(alpha: .55), light]).createShader(bounds);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..shader = LinearGradient(
          colors: [gold.withValues(alpha: .2), light.withValues(alpha: .7)],
        ).createShader(bounds)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(path, line);
    for (final p in points) {
      canvas.drawCircle(p, 3.5, Paint()..color = gold);
      canvas.drawCircle(p, 2, Paint()..color = dot);
    }
    canvas.drawCircle(points.last, 12, Paint()..color = gold.withValues(alpha: .18));
    canvas.drawCircle(points.last, 8, Paint()..color = gold.withValues(alpha: .35));
    canvas.drawCircle(points.last, 5, Paint()..color = light);
  }

  @override
  bool shouldRepaint(_Trend old) =>
      old.values != values || old.gold != gold || old.grid != grid || old.light != light || old.dot != dot;
}

@Preview(name: 'Exercise history trend')
Widget exerciseHistoryChartPreview() => const Material(
  child: ExerciseHistoryChart(
    exercise: ExerciseProgress(
      id: 'demo',
      name: 'Squat',
      metric: ProgressMetric(type: 'weight', unit: 'kg'),
      chart: [
        ProgressPoint(workoutId: '1', atMs: 0, value: 60),
        ProgressPoint(workoutId: '2', atMs: 86400000, value: 72),
      ],
    ),
  ),
);
