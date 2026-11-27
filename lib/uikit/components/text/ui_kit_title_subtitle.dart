import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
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
    final text = UiKitTheme.of(context).type;
    return Text.rich(
      TextSpan(
        style: text.body.main,
        children: [
          TextSpan(text: title),
          TextSpan(text: ' • $subtitle', style: text.bodySmall.secondary),
        ],
      ),
    );
  }
}

@Preview(name: 'Title and subtitle')
Widget uiKitTitleSubtitlePreview() => const UiKitPreviewBackground(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: UiKitTitleSubtitle(title: 'Legs & Gluts', subtitle: 'Mon'),
  ),
);
