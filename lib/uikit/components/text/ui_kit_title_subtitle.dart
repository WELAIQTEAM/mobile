import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitTitleSubtitle extends StatelessWidget {
  const UiKitTitleSubtitle({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final text = UiKitTheme.of(context).text;
    return Text.rich(
      TextSpan(
        style: text.s16.w600.primary,
        children: [
          TextSpan(text: title),
          TextSpan(text: ' • $subtitle', style: text.s14Muted),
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
