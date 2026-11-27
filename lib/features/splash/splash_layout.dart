import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class SplashLayout extends StatefulWidget {
  const SplashLayout({super.key, this.onAnimationFinished, this.onRetry});

  final VoidCallback? onAnimationFinished;
  final VoidCallback? onRetry;

  @override
  State<SplashLayout> createState() => _SplashLayoutState();
}

class _SplashLayoutState extends State<SplashLayout> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().then((_) => widget.onAnimationFinished?.call());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return UiKitScaffold(
      bodyBuilder: (_, insets) => Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _SplashGlow(theme.splashGlow)),
          Center(
            child: Transform.translate(
              offset: const Offset(0, -10),
              child: Semantics(
                label: 'WELAIQ',
                image: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 240,
                    height: 92.6419,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (_, _) {
                        final progress = reducedMotion ? 1.0 : _controller.value;
                        final reveal = const Interval(.50, 1, curve: Curves.easeOutCubic).transform(progress);
                        final tint = ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn);
                        return Stack(
                          children: [
                            Positioned(
                              left: 83,
                              top: 36,
                              width: 138,
                              height: 21,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: ClipRect(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: reveal,
                                    child: Transform.translate(
                                      offset: Offset(-19 * (1 - reveal), 0),
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 19),
                                        child: Assets.uikit.splashWordmark.svg(
                                          width: 119,
                                          height: 21,
                                          colorFilter: tint,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            for (var i = 0; i < 5; i++)
                              Positioned(
                                left: 19.6814 + i * 10.8421,
                                top: i.isEven ? 19.9276 : 38.7116,
                                child: _SplashTile(
                                  progress: Interval(i * .09, i * .09 + .14, curve: Curves.easeOut).transform(progress),
                                  tint: tint,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.onRetry != null)
            Positioned(
              left: insets.left + 16,
              right: insets.right + 16,
              bottom: insets.bottom + 16,
              child: UiKitButton.glass(label: 'Повторить', onPressed: widget.onRetry),
            ),
        ],
      ),
    );
  }
}

class _SplashTile extends StatelessWidget {
  const _SplashTile({required this.progress, required this.tint});
  final double progress;
  final ColorFilter tint;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: progress,
    child: Transform.scale(
      scale: .65 + .35 * progress,
      child: Assets.uikit.splashTile.svg(width: 20, height: 34, colorFilter: tint),
    ),
  );
}

class _SplashGlow extends CustomPainter {
  const _SplashGlow(this.gradient);
  final RadialGradient gradient;

  @override
  void paint(Canvas canvas, Size size) {
    // Figma's elliptical gradient has independent horizontal and vertical radii.
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width * 140.36 / 393, size.height * 473.33 / 852);
    const bounds = Rect.fromLTRB(-1, -1, 1, 1);
    canvas.drawOval(bounds, Paint()..shader = gradient.createShader(bounds));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SplashGlow oldDelegate) => gradient != oldDelegate.gradient;
}

@Preview(name: 'Splash', size: Size(393, 852))
Widget splashPreview() => const MaterialApp(home: SplashLayout());
