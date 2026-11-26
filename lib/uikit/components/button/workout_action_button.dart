import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class WorkoutActionButton extends StatelessWidget {
  const WorkoutActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.secondary = false,
    this.height = 52,
    this.labelStyle,
    this.loading = false,
    this.glowRadius = 12,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool secondary, loading;
  final double height;
  final TextStyle? labelStyle;
  final double glowRadius;

  @override
  Widget build(BuildContext context) {
    final content = InkWell(
      onTap: loading ? null : onPressed,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height, minWidth: double.infinity),
        child: loading
            ? const Center(
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: WorkoutColors.black),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 8)],
                  Flexible(
                    child: Text(
                      label.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: labelStyle ?? (secondary ? WorkoutText.secondaryAction : WorkoutText.featuredAction),
                    ),
                  ),
                ],
              ),
      ),
    );
    return Opacity(
      opacity: onPressed == null && !loading ? .5 : 1,
      child: secondary
          ? UiKitGradientSurface(child: content)
          : DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                boxShadow: [BoxShadow(color: WorkoutColors.buttonGlow, blurRadius: glowRadius)],
              ),
              child: Material(
                color: WorkoutColors.accent,
                borderRadius: BorderRadius.circular(100),
                clipBehavior: Clip.antiAlias,
                child: content,
              ),
            ),
    );
  }
}

@Preview(name: 'Workout action')
Widget workoutActionPreview() => WorkoutActionButton(label: 'Start workout', onPressed: () {});
