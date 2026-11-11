import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

@immutable
class UiKitProgressSegment {
  const UiKitProgressSegment({required this.percent, this.weight = 1})
    : assert(percent >= 0 && percent <= 100),
      assert(weight > 0 && weight < double.infinity);

  /// Completion percentage from 0 to 100.
  final double percent;

  /// Relative width compared with the other segments.
  final double weight;
}

class UiKitSegmentedProgress extends StatelessWidget {
  const UiKitSegmentedProgress({
    super.key,
    required this.timeLabel,
    required this.totalPercent,
    required this.segments,
  }) : assert(totalPercent >= 0 && totalPercent <= 100);

  final String timeLabel;
  final int totalPercent;
  final List<UiKitProgressSegment> segments;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Semantics(
      label: timeLabel,
      value: '$totalPercent%',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                style: theme.text.s14.w600.primary,
                children: [
                  TextSpan(text: timeLabel),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: SizedBox.square(
                        dimension: 4,
                        child: ColoredBox(color: theme.textPrimary),
                      ),
                    ),
                  ),
                  TextSpan(text: '$totalPercent%'),
                ],
              ),
            ),
            if (segments.isNotEmpty) ...[
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final totalWeight = segments.fold<double>(
                    0,
                    (sum, segment) => sum + segment.weight,
                  );
                  final gap = segments.length > 1
                      ? (constraints.maxWidth / (segments.length - 1)).clamp(0.0, 8.0)
                      : 0.0;
                  final available = constraints.maxWidth - gap * (segments.length - 1);
                  return Row(
                    children: [
                      for (var i = 0; i < segments.length; i++) ...[
                        if (i > 0) SizedBox(width: gap),
                        SizedBox(
                          width: available * segments[i].weight / totalWeight,
                          height: 8,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child: ColoredBox(
                              color: theme.surface,
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: segments[i].percent / 100,
                                child: ColoredBox(color: theme.accent),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Segmented progress')
Widget uiKitSegmentedProgressPreview() => const ColoredBox(
  color: UiKitColors.black24,
  child: SizedBox(
    width: 361,
    child: UiKitSegmentedProgress(
      timeLabel: '12:34',
      totalPercent: 42,
      segments: [
        UiKitProgressSegment(percent: 100, weight: 80),
        UiKitProgressSegment(percent: 30, weight: 209),
        UiKitProgressSegment(percent: 0, weight: 56),
      ],
    ),
  ),
);
