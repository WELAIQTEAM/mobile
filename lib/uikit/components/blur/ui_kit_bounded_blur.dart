import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

/// Samples the live background inside the panel's bounds. The caller clips
/// the output to the panel shape and the contents repaint independently.
class UiKitBoundedBlur extends StatelessWidget {
  const UiKitBoundedBlur({super.key, this.sigma = defaultSigma, required this.child});

  static const double defaultSigma = 4;
  final double sigma;
  final Widget child;

  @override
  Widget build(BuildContext context) => BackdropFilter(
    enabled: sigma > 0,
    filterConfig: ImageFilterConfig.blur(sigmaX: sigma, sigmaY: sigma, bounded: true),
    child: RepaintBoundary(child: child),
  );
}

@Preview(name: 'Bounded panel blur')
Widget boundedBlurPreview() => Builder(
  builder: (context) => SizedBox(
    width: 200,
    height: 120,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Row(
          children: [
            Expanded(
              child: ColoredBox(color: UiKitTheme.of(context).colors.bgSecondary, child: SizedBox.expand()),
            ),
            Expanded(
              child: ColoredBox(color: UiKitTheme.of(context).colors.bgAccent, child: SizedBox.expand()),
            ),
          ],
        ),
        ClipRect(child: UiKitBoundedBlur(child: SizedBox(width: 160, height: 64))),
      ],
    ),
  ),
);
