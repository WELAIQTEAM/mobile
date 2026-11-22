import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class HomeCollapsingHeader extends SliverPersistentHeaderDelegate {
  HomeCollapsingHeader({required this.topInset});

  final double topInset;

  @override
  double get minExtent => topInset + kToolbarHeight;

  @override
  double get maxExtent => topInset + 500;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final theme = UiKitTheme.of(context);
    final progress = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final collapsed = progress >= 0.99;

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!collapsed)
            Opacity(
              opacity: 1 - progress,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: maxExtent,
                    child: Assets.home.coach.image(fit: BoxFit.cover, alignment: Alignment.topCenter),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, theme.background],
                        stops: const [0.55, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (collapsed) const UiKitGlassPanel(radius: 0, child: SizedBox.expand()),
          if (!collapsed)
            Positioned(
              left: 16,
              bottom: collapsed ? kToolbarHeight : 120,
              child: Opacity(
                opacity: 1 - progress,
                child: Text('YOUR PROGRAM', style: theme.text.s12.w600.accent),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            height: collapsed ? kToolbarHeight : 120,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                collapsed ? 'FULL BODY STRENGTH' : 'FULL BODY\nSTRENGTH',
                style: theme.text.s28.w700.primary.copyWith(
                  fontFamily: 'BarlowCondensed',
                  fontFamilyFallback: const ['Sora', 'Manrope'],
                  fontWeight: FontWeight.w800,
                  fontSize: collapsed ? 28 : 60,
                  height: 1,
                ),
                maxLines: collapsed ? 1 : 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant HomeCollapsingHeader oldDelegate) => topInset != oldDelegate.topInset;
}
