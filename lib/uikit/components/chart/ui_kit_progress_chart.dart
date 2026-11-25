import 'dart:math' as math;

import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// A data-driven line chart; values are normalized to the available height.
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSparkline extends StatefulWidget {
  const UiKitSparkline({super.key, required this.values, this.showGrid = false});
  final List<double> values;
  final bool showGrid;

  @override
  State<UiKitSparkline> createState() => _UiKitSparklineState();
}

class _UiKitSparklineState extends State<UiKitSparkline> with TickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final AnimationController _transition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );
  late List<double> _from;
  late List<double> _to;

  @override
  void initState() {
    super.initState();
    _to = _normalize(widget.values);
    _from = _to;
    _transition.value = 1;
    if (_to.isNotEmpty) _reveal.forward();
  }

  @override
  void didUpdateWidget(covariant UiKitSparkline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (listEquals(oldWidget.values, widget.values)) return;
    final current = _interpolatedValues();
    _to = _normalize(widget.values);
    if (_to.isEmpty) {
      _from = _to;
      _transition.value = 1;
      _reveal.value = 0;
    } else if (current.isEmpty) {
      _from = _to;
      _transition.value = 1;
      _reveal.forward(from: 0);
    } else {
      _from = current;
      _transition.forward(from: 0);
    }
  }

  List<double> _interpolatedValues() {
    if (_from.length < 2 || _to.length < 2) return _to;
    final t = Curves.easeInOutCubic.transform(_transition.value);
    return List.generate(_to.length, (index) {
      final position = index / (_to.length - 1) * (_from.length - 1);
      final lower = position.floor();
      final upper = position.ceil();
      final start = _from[lower] + (_from[upper] - _from[lower]) * (position - lower);
      return start + (_to[index] - start) * t;
    });
  }

  List<double> _normalize(List<double> values) {
    if (values.isEmpty || values.any((value) => !value.isFinite)) return const [];
    final minValue = values.reduce(math.min);
    final range = values.reduce(math.max) - minValue;
    return values.map((value) => range == 0 ? .5 : (value - minValue) / range).toList(growable: false);
  }

  @override
  void dispose() {
    _reveal.dispose();
    _transition.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: Listenable.merge([_reveal, _transition]),
      builder: (context, _) => CustomPaint(
        painter: _SparklinePainter(
          values: disableAnimations ? _to : _interpolatedValues(),
          reveal: disableAnimations ? 1 : Curves.easeOutCubic.transform(_reveal.value),
          color: UiKitTheme.of(context).chartLine,
          showGrid: widget.showGrid,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.values, required this.reveal, required this.color, required this.showGrid});
  final List<double> values;
  final double reveal;
  final Color color;
  final bool showGrid;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * reveal, size.height));
    final points = List.generate(
      values.length,
      (i) => Offset(
        values.length == 1 ? size.width / 2 : 5 + (size.width - 10) * i / (values.length - 1),
        7 + (size.height - 14) * (1 - values[i]),
      ),
    );
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      line.lineTo(point.dx, point.dy);
    }
    final fill = Path.from(line)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: .18), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    if (showGrid) {
      for (final point in points) {
        canvas.drawLine(
          point,
          Offset(point.dx, size.height),
          Paint()
            ..color = color.withValues(alpha: .12)
            ..strokeWidth = 1,
        );
      }
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = color.withValues(alpha: .55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final point in points) {
      canvas.drawCircle(
        point,
        4,
        Paint()
          ..color = color.withValues(alpha: .5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(point, showGrid ? 2.5 : 1.5, Paint()..color = color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.reveal != reveal ||
      oldDelegate.color != color ||
      oldDelegate.showGrid != showGrid;
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitProgressChart extends StatelessWidget {
  const UiKitProgressChart({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.values,
    required this.labels,
  });
  final String title;
  final String value;
  final String subtitle;
  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.chartBorder),
        gradient: LinearGradient(
          colors: [theme.background.withValues(alpha: .12), theme.accent.withValues(alpha: .12)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.text.s16.w600.primary),
          _AnimatedPercentage(value: value, style: theme.text.s40.w600.accent),
          Text(subtitle, style: theme.text.s12Muted),
          SizedBox(height: 104, child: UiKitSparkline(values: values, showGrid: true)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final label in labels)
                Flexible(
                  child: Text(label.toUpperCase(), style: theme.chartLabelText, overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _AnimatedPercentage extends StatelessWidget {
  const _AnimatedPercentage({required this.value, required this.style});

  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final match = RegExp(r'^([+-]?)(\d+(?:[.,]\d+)?)(\s*%)$').firstMatch(value);
    if (match == null || MediaQuery.disableAnimationsOf(context)) return Text(value, style: style);
    final sign = match.group(1)!;
    final number = match.group(2)!;
    final separator = number.contains(',') ? ',' : '.';
    final decimals = number.contains(separator) ? number.split(separator).last.length : 0;
    final target = double.parse(number.replaceAll(',', '.')) * (sign == '-' ? -1 : 1);
    final suffix = match.group(3)!;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOutCubic,
      builder: (context, current, _) {
        final formatted = current.toStringAsFixed(decimals).replaceAll('.', separator);
        final prefix = current >= 0 && sign == '+' ? '+' : '';
        return Text('$prefix$formatted$suffix', style: style);
      },
    );
  }
}

@Preview(name: 'Progress chart')
Widget uiKitProgressChartPreview() => const ColoredBox(
  color: UiKitColors.ink950,
  child: SizedBox(
    width: 360,
    child: UiKitProgressChart(
      title: 'Total lifted this month',
      value: '+18%',
      subtitle: 'From 11,000 to 13,200 kg per workout',
      values: [11, 12, 13, 15],
      labels: ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
    ),
  ),
);

@Preview(name: 'Mini sparkline')
Widget uiKitSparklinePreview() => const ColoredBox(
  color: UiKitColors.ink950,
  child: SizedBox(width: 104, height: 41, child: UiKitSparkline(values: [3, 5, 6, 9], showGrid: true)),
);
