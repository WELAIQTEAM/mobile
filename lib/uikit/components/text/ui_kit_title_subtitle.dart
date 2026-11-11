import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

class UiKitTitleSubtitle extends StatelessWidget {
  const UiKitTitleSubtitle({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final text = theme.text;
    return Text.rich(
      TextSpan(
        style: text.s16.w600.primary,
        children: [
          TextSpan(text: title),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: SizedBox.square(
                dimension: 4,
                child: ColoredBox(color: theme.textSecondary),
              ),
            ),
          ),
          TextSpan(text: subtitle, style: text.s14.w400.secondary),
        ],
      ),
    );
  }
}

@Preview(name: 'Title and subtitle')
Widget uiKitTitleSubtitlePreview() => const ColoredBox(
  color: UiKitColors.blueGray950,
  child: Padding(
    padding: EdgeInsets.all(16),
    child: UiKitTitleSubtitle(title: 'Legs & Gluts', subtitle: 'Mon'),
  ),
);
