import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
import 'package:fitai/uikit/components/list/ui_kit_bullet_list.dart';
import 'package:fitai/uikit/components/text/ui_kit_title_subtitle.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UiKitSummaryCard extends StatelessWidget {
  const UiKitSummaryCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.chips,
    required this.items,
    this.footer,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final List<String> chips;
  final List<String> items;
  final String? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Semantics(
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 16, 8, 16),
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: UiKitTitleSubtitle(title: title, subtitle: subtitle),
                  ),
                  const SizedBox(width: 8),
                  Transform.flip(
                    flipX: true,
                    child: SvgPicture.asset(
                      'assets/uikit/chevron_right.svg',
                      colorFilter: ColorFilter.mode(
                        theme.textPrimary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final chip in chips) UiKitChip(label: chip)],
              ),
              const SizedBox(height: 24),
              UiKitBulletList(items: items, footer: footer),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Summary card')
Widget uiKitSummaryCardPreview() => const SizedBox(
  width: 361,
  child: UiKitSummaryCard(
    title: 'Legs & Gluts',
    subtitle: 'Mon',
    chips: ['50 min', '8 exercises', 'With equipment'],
    items: ['Cat-cow', 'Romanian deadlift', 'Cable kickback', 'Abductor machine'],
    footer: '+ 4 more',
  ),
);
