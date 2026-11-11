import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

class UiKitExerciseItem extends StatelessWidget {
  const UiKitExerciseItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
  });

  final String title;
  final String subtitle;
  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    final text = UiKitTheme.of(context).text;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image(image: image, width: 60, height: 60, fit: BoxFit.cover),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.s16.w600.primary),
              Text(subtitle, style: text.s14.w400.secondary),
            ],
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'Exercise item')
Widget uiKitExerciseItemPreview() => const ColoredBox(
  color: UiKitColors.blueGray950,
  child: SizedBox(
    width: 320,
    child: UiKitExerciseItem(
      title: 'Hip circles',
      subtitle: '1 min x 2 sets',
      image: AssetImage('assets/workout/bench_press.jpg'),
    ),
  ),
);
