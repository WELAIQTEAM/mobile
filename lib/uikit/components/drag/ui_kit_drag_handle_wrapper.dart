import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitDragHandleWrapper extends StatelessWidget {
  const UiKitDragHandleWrapper({
    super.key,
    required this.child,
    this.handleBuilder,
  });

  final Widget child;
  final Widget Function(BuildContext context, Widget handle)? handleBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final handle = Center(
      child: SvgPicture.asset(
        Assets.uikit.dragHandle.path,
        colorFilter: ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn),
      ),
    );

    return Row(
      children: [
        Expanded(child: child),
        const SizedBox(width: 8),
        SizedBox.square(
          dimension: 24,
          child: handleBuilder?.call(context, handle) ?? handle,
        ),
      ],
    );
  }
}

@Preview(name: 'Exercise with drag handle')
Widget uiKitDragHandleWrapperPreview() => const UiKitPreviewBackground(
  child: SizedBox(
    width: 361,
    child: UiKitDragHandleWrapper(
      child: UiKitExerciseItem(
        title: 'Hip circles',
        subtitle: '1 min x 2 sets',
        image: AssetImage('assets/workout/bench_press.jpg'),
      ),
    ),
  ),
);
