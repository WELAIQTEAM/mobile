import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitBulletItem extends StatelessWidget {
  const UiKitBulletItem({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, top: 8, right: 9),
          child: SizedBox.square(
            dimension: 4,
            child: ColoredBox(color: theme.colors.textMain),
          ),
        ),
        Expanded(child: Text(text, style: theme.type.bodySmall.main)),
      ],
    );
  }
}

@Preview(name: 'Bullet item')
Widget uiKitBulletItemPreview() => const UiKitPreviewBackground(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: UiKitBulletItem(text: 'Cat-cow'),
  ),
);
