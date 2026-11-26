import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/material.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitExerciseItem extends StatelessWidget {
  const UiKitExerciseItem({
    super.key,
    required this.title,
    required this.subtitle,
    this.image,
    this.imageSize = 60,
    this.imageFilterQuality = FilterQuality.medium,
    this.imageBackgroundColor,
    this.imageRadius = 8,
    this.imageSpacing = 8,
    this.onTap,
    this.trailing,
    this.titleStyle,
    this.subtitleStyle,
    this.subtitleSpacing = 0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.titleMaxLines,
    this.titlePrefix,
    this.subtitleLeading,
    this.onSubtitleTap,
  });

  final String title;
  final String subtitle;
  final ImageProvider? image;
  final double imageSize;
  final FilterQuality imageFilterQuality;
  final Color? imageBackgroundColor;
  final double imageRadius;
  final double imageSpacing;
  final VoidCallback? onTap;
  final Widget? trailing;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final double subtitleSpacing;
  final CrossAxisAlignment crossAxisAlignment;
  final int? titleMaxLines;
  final Widget? titlePrefix;
  final Widget? subtitleLeading;
  final VoidCallback? onSubtitleTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final text = theme.text;
    final placeholder = ColoredBox(
      color: imageBackgroundColor == null ? theme.surface : Colors.transparent,
      child: SizedBox.square(
        dimension: imageSize,
        child: Icon(Icons.fitness_center, color: theme.textSecondary),
      ),
    );
    final thumbnail = image == null
        ? placeholder
        : Image(
            image: image!,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.cover,
            filterQuality: imageFilterQuality,
            errorBuilder: (_, _, _) => placeholder,
          );
    return Semantics(
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(imageRadius),
              child: imageBackgroundColor == null
                  ? thumbnail
                  : ColoredBox(color: imageBackgroundColor!, child: thumbnail),
            ),
            SizedBox(width: imageSpacing),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ?titlePrefix,
                  Text(
                    title,
                    style: titleStyle ?? text.s16.w600.primary,
                    maxLines: titleMaxLines,
                    overflow: titleMaxLines == null ? null : TextOverflow.ellipsis,
                  ),
                  if (subtitle.isNotEmpty) ...[
                    if (subtitleSpacing > 0) SizedBox(height: subtitleSpacing),
                    if (subtitleLeading case final leading?)
                      InkWell(
                        onTap: onSubtitleTap,
                        child: Row(
                          children: [
                            leading,
                            const SizedBox(width: 4),
                            Flexible(child: Text(subtitle, style: subtitleStyle ?? text.s14.w400.secondary)),
                          ],
                        ),
                      )
                    else
                      Text(subtitle, style: subtitleStyle ?? text.s14.w400.secondary),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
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

@Preview(name: 'Exercise without image')
Widget uiKitExerciseItemWithoutImagePreview() => const ColoredBox(
  color: UiKitColors.blueGray950,
  child: SizedBox(
    width: 320,
    child: UiKitExerciseItem(title: 'Hip circles', subtitle: '1 min x 2 sets'),
  ),
);

@Preview(name: 'Exercise action sheet header')
Widget uiKitExerciseActionHeaderPreview() => Builder(
  builder: (context) {
    final text = UiKitTheme.of(context).text;
    return ColoredBox(
      color: UiKitColors.ink950,
      child: SizedBox(
        width: 333,
        child: UiKitExerciseItem(
          title: 'Goblet squat',
          subtitle: 'Choose an action for this exercise.',
          image: const AssetImage('assets/workout/bench_press.jpg'),
          titleStyle: text.s24Line32.w700.primary,
          subtitleStyle: text.s14Muted,
          subtitleSpacing: 4,
          crossAxisAlignment: CrossAxisAlignment.end,
        ),
      ),
    );
  },
);
