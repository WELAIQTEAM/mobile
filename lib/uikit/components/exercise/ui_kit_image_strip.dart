import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitImageStrip extends StatelessWidget {
  const UiKitImageStrip({
    super.key,
    required this.images,
    required this.height,
    this.padding = EdgeInsets.zero,
  });

  final List<ImageProvider> images;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: images.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image(
            image: images[index],
            width: height,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => SizedBox.square(
              dimension: height,
              child: ColoredBox(color: theme.colors.bgControl),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Image strip')
Widget uiKitImageStripPreview() => const SizedBox(
  width: 240,
  child: UiKitImageStrip(
    height: 56,
    padding: EdgeInsets.symmetric(horizontal: 12),
    images: [
      AssetImage('assets/workout/bench_press.jpg'),
      AssetImage('assets/workout/bench_press.jpg'),
      AssetImage('assets/workout/bench_press.jpg'),
      AssetImage('assets/workout/bench_press.jpg'),
      AssetImage('assets/workout/bench_press.jpg'),
    ],
  ),
);
