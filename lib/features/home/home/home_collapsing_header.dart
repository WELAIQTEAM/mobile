import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_blurred_surface.dart';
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
          if (collapsed) const UiKitBlurredSurface(child: SizedBox.expand()),
          if (!collapsed)
            Positioned(
              left: 16,
              bottom: kToolbarHeight,
              child: Opacity(
                opacity: 1 - progress,
                child: Text('ВАША ПРОГРАММА', style: theme.text.s12Muted),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            height: kToolbarHeight,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Full Body Strength',
                style: theme.text.s28.w700.primary,
                maxLines: 1,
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
