import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/drag/ui_kit_drag_handle_wrapper.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

@immutable
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSupersetItemData {
  const UiKitSupersetItemData({
    required this.title,
    required this.subtitle,
    required this.image,
    this.id,
    this.onTap,
    this.trailing,
    this.details,
  });

  final String title;
  final String subtitle;
  final ImageProvider? image;
  final String? id;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Widget? details;
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSuperset extends StatefulWidget {
  const UiKitSuperset({
    super.key,
    required this.label,
    required this.items,
    this.onSwap,
    this.handleBuilder,
    this.readOnly = false,
  });

  final String label;
  final bool readOnly;
  final List<UiKitSupersetItemData> items;
  final ValueChanged<int>? onSwap;
  final Widget Function(BuildContext context, Widget handle)? handleBuilder;

  @override
  State<UiKitSuperset> createState() => _UiKitSupersetState();
}

class _UiKitSupersetState extends State<UiKitSuperset> {
  int? _swappedIndex;

  void _swap(int index) {
    if (widget.onSwap == null) return;
    setState(() => _swappedIndex = index);
    widget.onSwap!(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final items = widget.items;
    final onSwap = widget.onSwap;
    if (widget.readOnly) {
      return DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: theme.colors.textAccent, width: 2)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.label.toUpperCase(), style: theme.type.finePrint.secondary),
              const SizedBox(height: 8),
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 20),
                UiKitExerciseItem(
                  title: items[i].title,
                  subtitle: items[i].subtitle,
                  image: items[i].image,
                  onTap: items[i].onTap,
                  trailing: items[i].trailing,
                ),
                if (items[i].details != null) ...[
                  const SizedBox(height: 8),
                  items[i].details!,
                ],
              ],
            ],
          ),
        ),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 2, child: ColoredBox(color: theme.colors.textAccent)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                UiKitDragHandleWrapper(
                  handleBuilder: widget.handleBuilder,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(widget.label.toUpperCase(), style: theme.type.finePrint.secondary),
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
                                child: SizedBox(
                                  width: 20,
                                  height: 8,
                                  child: OverflowBox(
                                    minHeight: 20,
                                    maxHeight: 20,
                                    minWidth: 20,
                                    maxWidth: 20,
                                    child: Semantics(
                                      button: onSwap != null,
                                      label: 'Поменять местами упражнения $i и ${i + 1}',
                                      child: GestureDetector(
                                        onTap: onSwap == null ? null : () => _swap(i - 1),
                                        behavior: HitTestBehavior.opaque,
                                        child: SvgPicture.asset(
                                          Assets.uikit.swapVertical.path,
                                          colorFilter: ColorFilter.mode(
                                            theme.colors.textSecondary,
                                            BlendMode.srcIn,
                                          ),
                                          excludeFromSemantics: true,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          Row(
                            children: [
                              Semantics(
                                button: onSwap != null && items.length > 1,
                                label: 'Поменять упражнения местами',
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: onSwap == null || items.length < 2 ? null : () => _swap(i == 0 ? 0 : i - 1),
                                  child: const SizedBox(width: 28, height: 60),
                                ),
                              ),
                              Expanded(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  switchInCurve: Curves.easeInOut,
                                  switchOutCurve: Curves.easeInOut,
                                  layoutBuilder: (current, previous) => Stack(
                                    alignment: Alignment.centerLeft,
                                    clipBehavior: Clip.none,
                                    children: [...previous, ?current],
                                  ),
                                  transitionBuilder: (child, animation) {
                                    final direction = i == _swappedIndex ? 1.0 : -1.0;
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween(
                                          begin: Offset(0, direction * 1.1),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: UiKitExerciseItem(
                                    key: ValueKey(items[i].id ?? items[i].title),
                                    title: items[i].title,
                                    subtitle: items[i].subtitle,
                                    image: items[i].image,
                                    onTap: items[i].onTap,
                                    trailing: items[i].trailing,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (items[i].details != null) ...[
                            const SizedBox(height: 8),
                            items[i].details!,
                          ],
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
Widget uiKitSupersetPreview() => const UiKitPreviewBackground(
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

@Preview(name: 'Superset with actions')
Widget uiKitSupersetActionsPreview() => UiKitPreviewBackground(
  child: SizedBox(
    width: 361,
    child: UiKitSuperset(
      label: 'Superset 1 • 3 rounds',
      onSwap: (_) {},
      items: [
        UiKitSupersetItemData(
          title: 'Romanian deadlift',
          subtitle: '10 reps',
          image: null,
          trailing: SvgPicture.asset(Assets.uikit.iconMore.path),
        ),
        UiKitSupersetItemData(
          title: 'Goblet squat',
          subtitle: '12 reps',
          image: null,
          trailing: SvgPicture.asset(Assets.uikit.iconMore.path),
        ),
      ],
    ),
  ),
);

@Preview(name: 'Completed superset')
Widget uiKitCompletedSupersetPreview() => const UiKitPreviewBackground(
  child: SizedBox(
    width: 361,
    child: UiKitSuperset(
      label: 'Суперсет 1 · 3 круга',
      readOnly: true,
      items: [
        UiKitSupersetItemData(title: 'Romanian deadlift', subtitle: '', image: null, details: Text('3 подхода')),
        UiKitSupersetItemData(title: 'Goblet squat', subtitle: '', image: null, details: Text('3 подхода')),
      ],
    ),
  ),
);
