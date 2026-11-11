import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class FitShimmer extends StatefulWidget {
  const FitShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<FitShimmer> createState() => _FitShimmerState();
}

class _FitShimmerState extends State<FitShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Semantics(
      label: 'Загрузка',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) => ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment(-2 + _controller.value * 4, 0),
              end: Alignment(-1 + _controller.value * 4, 0),
              colors: [theme.surface, Color.alphaBlend(theme.overlayBright, theme.surface), theme.surface],
            ).createShader(bounds),
            child: child,
          ),
        ),
      ),
    );
  }
}

class FitShimmerBlock extends StatelessWidget {
  const FitShimmerBlock({super.key, this.width, required this.height, this.radius = 8});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: UiKitTheme.of(context).surface,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
