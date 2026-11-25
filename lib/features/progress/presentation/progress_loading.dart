import 'package:fitai/uikit/components/shimmer/ui_kit_shimmer.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ProgressChartPlaceholder extends StatelessWidget {
  const ProgressChartPlaceholder({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    height: compact ? 224 : 240,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: UiKitTheme.of(context).surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: UiKitTheme.of(context).chartBorder),
    ),
    child: UiKitShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const UiKitShimmerBlock(width: 150, height: 16),
          if (!compact) ...[
            const SizedBox(height: 12),
            const UiKitShimmerBlock(width: 100, height: 36),
            const SizedBox(height: 8),
            const UiKitShimmerBlock(width: 180, height: 12),
          ],
          const Spacer(),
          const UiKitShimmerBlock(height: 1),
          const SizedBox(height: 24),
          const UiKitShimmerBlock(height: 1),
          const SizedBox(height: 24),
          const UiKitShimmerBlock(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 3; i++) const UiKitShimmerBlock(width: 36, height: 8),
            ],
          ),
        ],
      ),
    ),
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ProgressListPlaceholder extends StatelessWidget {
  const ProgressListPlaceholder({super.key, this.history = false, this.count = 3});
  final bool history;
  final int count;

  @override
  Widget build(BuildContext context) => UiKitShimmer(
    child: Column(
      children: [
        for (var i = 0; i < count; i++) ...[
          SizedBox(
            height: history ? 64 : 68,
            child: Row(
              children: [
                if (!history) ...[const UiKitShimmerBlock(width: 68, height: 68), const SizedBox(width: 8)],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const UiKitShimmerBlock(width: 100, height: 14),
                      const SizedBox(height: 8),
                      const UiKitShimmerBlock(width: 75, height: 12),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                UiKitShimmerBlock(width: history ? 120 : 96, height: history ? 14 : 32),
              ],
            ),
          ),
          if (i + 1 < count) SizedBox(height: history ? 0 : 12),
        ],
      ],
    ),
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ProgressDetailsHeaderPlaceholder extends StatelessWidget {
  const ProgressDetailsHeaderPlaceholder({super.key});

  @override
  Widget build(BuildContext context) => const UiKitShimmer(
    child: Row(
      children: [
        UiKitShimmerBlock(width: 88, height: 88, radius: 16),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UiKitShimmerBlock(width: 140, height: 16),
            SizedBox(height: 10),
            UiKitShimmerBlock(width: 95, height: 36),
          ],
        ),
      ],
    ),
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ProgressStatisticsPlaceholder extends StatelessWidget {
  const ProgressStatisticsPlaceholder({super.key});

  @override
  Widget build(BuildContext context) => UiKitShimmer(
    child: Row(
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          const Expanded(child: UiKitShimmerBlock(height: 60, radius: 12)),
        ],
      ],
    ),
  );
}

/// Keeps the old plot visible while clearly marking it as being updated.
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ProgressChartUpdating extends StatelessWidget {
  const ProgressChartUpdating({super.key, required this.updating, required this.child});
  final bool updating;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: CustomPaint(painter: _ChartGlow(UiKitTheme.of(context).accent, UiKitTheme.of(context).onGold)),
      ),
      AnimatedOpacity(
        opacity: updating ? .65 : 1,
        duration: const Duration(milliseconds: 200),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: UiKitTheme.of(context).sheetBarrier, offset: const Offset(0, 14), blurRadius: 32),
            ],
          ),
          child: child,
        ),
      ),
      if (updating)
        Positioned(
          right: 16,
          top: 18,
          child: UiKitShimmer(child: const UiKitShimmerBlock(width: 48, height: 4, radius: 2)),
        ),
    ],
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _ChartGlow extends CustomPainter {
  const _ChartGlow(this.accent, this.base);
  final Color accent;
  final Color base;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 361;
    final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36);
    // The design positions the two diffused light sources behind the chart glass.
    canvas.drawOval(
      Rect.fromLTWH(14 * scale, 60, 170 * scale, 90),
      paint..color = Color.lerp(base, accent, .35)!.withValues(alpha: .14),
    );
    canvas.drawOval(Rect.fromLTWH(154 * scale, 120, 200 * scale, 90), paint..color = accent.withValues(alpha: .18));
  }

  @override
  bool shouldRepaint(_ChartGlow oldDelegate) => accent != oldDelegate.accent || base != oldDelegate.base;
}
