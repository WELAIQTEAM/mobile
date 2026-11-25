import 'dart:math' as math;
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ProgressVolumeCard extends StatelessWidget {
  const ProgressVolumeCard({super.key, required this.summary, required this.averages});
  final ProgressSummary summary;
  final List<double>? averages;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final values = averages ?? [for (final b in summary.chart) b.valueKg];
    final first = values.firstOrNull ?? 0, last = values.lastOrNull ?? 0;
    final change = values.length > 1 && first > 0 ? (last - first) / first * 100 : null;
    final max = values.fold<double>(0, math.max);
    final date = summary.chart.firstOrNull?.fromMs;
    final weeks = summary.chart.length - 1;
    final weekly =
        summary.chart.isNotEmpty &&
        summary.chart.every(
          (b) =>
              ((b.toMs - b.fromMs) - const Duration(days: 7).inMilliseconds).abs() <=
              const Duration(hours: 1).inMilliseconds,
        );
    final comparison = change == null || date == null
        ? ''
        : "${change < 0
              ? 'Down from'
              : change > 0
              ? 'Up from'
              : 'Unchanged from'} ${journalMetricNumber(first)} kg ${weekly ? '${weeks == 4 ? 'four' : weeks} ${weeks == 1 ? 'week' : 'weeks'} ago' : '· ${journalEditorDate(DateTime.fromMillisecondsSinceEpoch(date), weekday: false)}'}";
    return UiKitGradientSurface(
      panel: true,
      radius: 24,
      child: Padding(
        padding: const EdgeInsets.only(left: 17, right: 17, top: 17, bottom: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(averages == null ? 'TOTAL LIFTED' : 'TOTAL LIFTED · AVG PER WORKOUT', style: t.text.phaseLabel),
            const SizedBox(height: 4),
            Row(
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        text: journalMetricNumber(averages == null ? summary.totalLiftedKg : last),
                        style: t.text.progressHero,
                        children: [TextSpan(text: ' KG', style: t.text.progressUnit)],
                      ),
                    ),
                  ),
                ),
                if (change != null) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: t.accent.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: t.accentBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(change < 0 ? Icons.arrow_drop_down : Icons.arrow_drop_up, size: 14, color: t.accent),
                        Text('${change.abs().round()}%', style: t.text.videoEyebrow),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            if (comparison.isNotEmpty) Text(comparison, style: t.text.caption),
            const SizedBox(height: 8),
            SizedBox(
              height: 146 + (MediaQuery.textScalerOf(context).scale(14) - 14).clamp(0, 100) * 1.3,
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _Grid(t.glassDivider))),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 10,
                    children: [
                      for (final (i, value) in values.indexed)
                        Expanded(
                          child: Semantics(
                            label: '${_label(i, weekly)}, ${journalMetricNumber(value)} kg',
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (i == values.length - 1)
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: t.accent,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [BoxShadow(color: t.accent.withValues(alpha: .5), blurRadius: 12)],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        child: Text(_compact(value), style: t.text.progressBarLabel),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Container(
                                  height: max > 0 ? math.max(2.0, 111 * value / max) : 2,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12),
                                      bottom: Radius.circular(4),
                                    ),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: i == values.length - 1
                                          ? [t.chartHighlight, t.accent.withValues(alpha: .55)]
                                          : [t.accent.withValues(alpha: .42), t.accent.withValues(alpha: .06)],
                                    ),
                                    border: Border(top: BorderSide(color: t.goldLight.withValues(alpha: .6))),
                                    boxShadow: i == values.length - 1
                                        ? [BoxShadow(color: t.accent.withValues(alpha: .55), blurRadius: 24)]
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              spacing: 10,
              children: [
                for (var i = 0; i < values.length; i++)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _label(i, weekly),
                        style: i == values.length - 1 ? t.text.videoBadge : t.text.progressAxisLabel,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _label(int i, bool weekly) => weekly
      ? (i == summary.chart.length - 1 ? 'This wk' : 'Wk ${i + 1}')
      : journalEditorDate(DateTime.fromMillisecondsSinceEpoch(summary.chart[i].fromMs), weekday: false);
  String _compact(double v) => v >= 1000 ? '${journalMetricNumber(v / 1000)}K' : journalMetricNumber(v);
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _Grid extends CustomPainter {
  const _Grid(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 0; y < 3; y++) {
      final dy = size.height * (.16 + y * .28);
      for (double x = 0; x < size.width; x += 6) {
        canvas.drawLine(Offset(x, dy), Offset(x + 2, dy), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Grid old) => old.color != color;
}

@Preview(name: 'Progress volume')
Widget progressVolumePreview() => const Material(
  child: ProgressVolumeCard(
    summary: ProgressSummary(
      range: ProgressRange(fromMs: 0, toMs: 1),
      totalLiftedKg: 13200,
      best: [],
      chart: [ProgressInterval(fromMs: 0, toMs: 1, valueKg: 13200)],
    ),
    averages: [13200],
  ),
);
