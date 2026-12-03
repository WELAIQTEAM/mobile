import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class WorkoutActionButton extends StatelessWidget {
  const WorkoutActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.secondary = false,
    this.retainAppearanceWhenDisabled = false,
    this.boundedBlur = false,
    this.blur = true,
    this.height = 52,
    this.labelStyle,
    this.loading = false,
    this.glowRadius = 20,
  });

  final bool boundedBlur;
  final bool blur;
  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool secondary, loading, retainAppearanceWhenDisabled;
  final double height;
  final TextStyle? labelStyle;
  final double glowRadius;

  @override
  Widget build(BuildContext context) {
    return UiKitButton(
      label: label,
      onPressed: onPressed,
      height: height,
      leading: leading,
      leadingSpacing: 8,
      loading: loading,
      retainAppearanceWhenDisabled: retainAppearanceWhenDisabled,
      blur: blur,
      boundedBlur: boundedBlur,
      labelStyle: labelStyle,
      variant: secondary ? UiKitButtonVariant.secondary : UiKitButtonVariant.primary,
      glow: !secondary && glowRadius > 0,
      glowRadius: glowRadius,
    );
  }
}

@Preview(name: 'Workout action')
Widget workoutActionPreview() => WorkoutActionButton(label: 'Start workout', onPressed: () {});
