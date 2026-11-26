import 'dart:ui' as ui;

import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitBlurredSurface extends StatelessWidget {
  const UiKitBlurredSurface({super.key, required this.child, this.blur = true, this.tint, this.boundedBlur = false});

  final bool blur;
  final bool boundedBlur;
  final Color? tint;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final surfaceColor = tint ?? theme.navigationSurface;
    final fill = blur
        ? surfaceColor
        : Color.alphaBlend(
            surfaceColor,
            Color.alphaBlend(Colors.black26, theme.background),
          );
    final surface = ColoredBox(
      color: fill,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x29FFFFFF), Color(0x0AFFFFFF), Color(0x12FFFFFF)],
            stops: [0, .45, 1],
          ),
        ),
        child: boundedBlur ? RepaintBoundary(child: child) : child,
      ),
    );
    return ClipRect(
      child: BackdropFilter(
        enabled: blur,
        filter: boundedBlur ? null : ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9),
        filterConfig: boundedBlur ? const ImageFilterConfig.blur(sigmaX: 4, sigmaY: 4, bounded: true) : null,
        child: surface,
      ),
    );
  }
}
