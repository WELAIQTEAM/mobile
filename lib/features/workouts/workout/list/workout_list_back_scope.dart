import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class WorkoutListBackScope extends StatelessWidget {
  const WorkoutListBackScope({super.key, required this.onBack, required this.child});

  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      // Cupertino disables its native-style edge recognizer when canPop is false.
      child: Theme.of(context).platform == TargetPlatform.iOS
          ? Stack(
              fit: StackFit.expand,
              children: [
                child,
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: math.max(
                    20.0,
                    Directionality.of(context) == TextDirection.ltr
                        ? MediaQuery.paddingOf(context).left
                        : MediaQuery.paddingOf(context).right,
                  ),
                  child: _BackSwipe(onBack: onBack),
                ),
              ],
            )
          : child,
    );
  }
}

class _BackSwipe extends StatefulWidget {
  const _BackSwipe({required this.onBack});

  final VoidCallback onBack;

  @override
  State<_BackSwipe> createState() => _BackSwipeState();
}

class _BackSwipeState extends State<_BackSwipe> {
  double distance = 0;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      dragStartBehavior: DragStartBehavior.down,
      onHorizontalDragStart: (_) => distance = 0,
      onHorizontalDragUpdate: (update) => distance += direction * update.primaryDelta!,
      onHorizontalDragEnd: (end) {
        final speed = direction * end.primaryVelocity!;
        if (speed >= 400 || (distance >= 64 && speed > -400)) widget.onBack();
      },
    );
  }
}
