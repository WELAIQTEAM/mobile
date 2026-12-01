import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_image_strip.dart';
import 'package:fitai/uikit/components/list/ui_kit_bullet_list.dart';
import 'package:fitai/uikit/components/text/ui_kit_title_subtitle.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSummaryCard extends StatelessWidget {
  const UiKitSummaryCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.chips,
    required this.items,
    this.images = const [],
    this.footer,
    this.onTap,
    this.chipWidgets,
  });

  final String title;
  final String subtitle;
  final List<String> chips;
  final List<String> items;
  final List<ImageProvider> images;
  final String? footer;
  final VoidCallback? onTap;
  final List<Widget>? chipWidgets;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Semantics(
      button: onTap != null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            color: theme.colors.bgSecondary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: UiKitTitleSubtitle(title: title, subtitle: subtitle),
                      ),
                      const SizedBox(width: 8),
                      Transform.flip(
                        flipX: true,
                        child: SvgPicture.asset(
                          Assets.uikit.chevronRight.path,
                          colorFilter: ColorFilter.mode(theme.colors.textMain, BlendMode.srcIn),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: chipWidgets ?? [for (final chip in chips) UiKitChip(label: chip)],
                  ),
                ),
                if (images.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Opacity(
                    opacity: 0.6,
                    child: UiKitImageStrip(
                      images: images,
                      height: 54,
                      padding: const EdgeInsets.only(left: 12, right: 8),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: UiKitBulletList(items: items, footer: footer),
                ),
              ],
            ),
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
    images: [AssetImage('assets/workout/bench_press.jpg'), AssetImage('assets/workout/bench_press.jpg')],
    items: ['Cat-cow', 'Romanian deadlift', 'Cable kickback', 'Abductor machine'],
    footer: '+ 4 more',
  ),
);

@Preview(name: 'Summary card without images')
Widget uiKitSummaryCardWithoutImagesPreview() => const SizedBox(
  width: 361,
  child: UiKitSummaryCard(
    title: 'Workout',
    subtitle: 'Mon',
    chips: ['0 exercises'],
    items: [],
    footer: 'No exercises yet',
  ),
);
