import 'package:fitai/uikit/components/drag/ui_kit_drag_handle_wrapper.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';
// import 'package:flutter_svg/flutter_svg.dart';

@immutable
class UiKitSupersetItemData {
  const UiKitSupersetItemData({
    required this.title,
    required this.subtitle,
    required this.image,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final ImageProvider? image;
  final VoidCallback? onTap;
}

class UiKitSuperset extends StatelessWidget {
  const UiKitSuperset({
    super.key,
    required this.label,
    required this.items,
    // this.onSwap,
    // this.swapSemanticsLabel,
    this.handleBuilder,
  });

  final String label;
  final List<UiKitSupersetItemData> items;
  // Restore the swap action when changing item order is supported.
  // final VoidCallback? onSwap;
  // final String? swapSemanticsLabel;
  final Widget Function(BuildContext context, Widget handle)? handleBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 2, child: ColoredBox(color: theme.accent)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                UiKitDragHandleWrapper(
                  handleBuilder: handleBuilder,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      label.toUpperCase(),
                      style: theme.text.s10.w400.secondary,
                    ),
                  ),
                ),
                if (items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0)
                            SizedBox(
                              height: 8,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                // child: i == 1
                                //     ? OverflowBox(
                                //         minHeight: 20,
                                //         maxHeight: 20,
                                //         minWidth: 20,
                                //         maxWidth: 20,
                                //         child: Semantics(
                                //           button: onSwap != null,
                                //           label: swapSemanticsLabel,
                                //           child: GestureDetector(
                                //             onTap: onSwap,
                                //             behavior: HitTestBehavior.opaque,
                                //             child: SvgPicture.asset(
                                //               'assets/uikit/swap_vertical.svg',
                                //               colorFilter: ColorFilter.mode(
                                //                 theme.textSecondary,
                                //                 BlendMode.srcIn,
                                //               ),
                                //             ),
                                //           ),
                                //         ),
                                //       )
                                //     : null,
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.only(left: 28),
                            child: UiKitExerciseItem(
                              title: items[i].title,
                              subtitle: items[i].subtitle,
                              image: items[i].image,
                              onTap: items[i].onTap,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Superset')
Widget uiKitSupersetPreview() => const ColoredBox(
  color: UiKitColors.blueGray950,
  child: SizedBox(
    width: 361,
    child: UiKitSuperset(
      label: 'Superset 1 • 3 rounds',
      items: [
        UiKitSupersetItemData(
          title: 'Romanian deadlift',
          subtitle: '10 reps',
          image: AssetImage('assets/workout/bench_press.jpg'),
        ),
        UiKitSupersetItemData(
          title: 'Goblet squat',
          subtitle: '12 reps',
          image: AssetImage('assets/workout/bench_press.jpg'),
        ),
      ],
    ),
  ),
);
