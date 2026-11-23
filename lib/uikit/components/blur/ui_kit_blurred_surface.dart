import 'dart:ui';

import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class UiKitBlurredSurface extends StatelessWidget {
  const UiKitBlurredSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
      child: ColoredBox(
        color: UiKitTheme.of(context).navigationSurface,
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
