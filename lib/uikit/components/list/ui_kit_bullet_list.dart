import 'package:fitai/uikit/components/list/ui_kit_bullet_item.dart';
import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitBulletList extends StatelessWidget {
  const UiKitBulletList({super.key, required this.items, this.footer});

  final List<String> items;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final text = UiKitTheme.of(context).type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 4),
          UiKitBulletItem(text: items[i]),
        ],
        if (footer != null) ...[
          if (items.isNotEmpty) const SizedBox(height: 4),
          Text(footer!, style: text.caption.secondary),
        ],
      ],
    );
  }
}

@Preview(name: 'Bullet list')
Widget uiKitBulletListPreview() => const UiKitPreviewBackground(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: UiKitBulletList(
      items: ['Cat-cow', 'Romanian deadlift', 'Cable kickback'],
      footer: '+ 4 more',
    ),
  ),
);
