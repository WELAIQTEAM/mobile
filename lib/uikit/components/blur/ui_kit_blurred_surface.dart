import 'dart:ui';

import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class UiKitBlurredSurface extends StatelessWidget {
  const UiKitBlurredSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: ColoredBox(
        color: UiKitTheme.of(context).background.withValues(alpha: 0.35),
        child: child,
      ),
    ),
  );
}
