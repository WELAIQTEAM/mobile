import 'dart:ui';

import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class UiKitBlurredSurface extends StatelessWidget {
  const UiKitBlurredSurface({super.key, required this.child, this.blur = true});

  final bool blur;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final tint = blur
        ? theme.navigationSurface
        : Color.alphaBlend(
            theme.navigationSurface,
            Color.alphaBlend(Colors.black26, theme.background),
          );
    return ClipRect(
      child: BackdropFilter(
        enabled: blur,
        filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
        child: ColoredBox(
          color: tint,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x29FFFFFF), Color(0x0AFFFFFF), Color(0x12FFFFFF)],
                stops: [0, .45, 1],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
