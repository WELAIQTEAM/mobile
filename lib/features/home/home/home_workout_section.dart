import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class HomeWorkoutSections extends StatelessWidget {
  const HomeWorkoutSections({
    super.key,
    this.dayTitle = 'TODAY',
    this.emptyDay,
    this.onAllWorkouts,
    required this.featuredCount,
    required this.availableCount,
    required this.featuredBuilder,
    required this.availableBuilder,
  });

  final VoidCallback? onAllWorkouts;
  final String dayTitle;
  final Widget? emptyDay;
  final int featuredCount;
  final int availableCount;
  final IndexedWidgetBuilder featuredBuilder;
  final IndexedWidgetBuilder availableBuilder;

  @override
  Widget build(BuildContext context) {
    final hasDay = featuredCount > 0 || emptyDay != null;
    final headingStyle = UiKitTheme.of(context).type.h2.main;
    Widget heading(String title, {double top = 0, required double bottom, VoidCallback? action}) => SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(top: top, bottom: bottom),
        child: action == null
            ? Text(title, style: headingStyle)
            : Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(child: Text(title, style: headingStyle)),
                  InkWell(
                    onTap: action,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text('All workouts', style: UiKitTheme.of(context).type.caption.accent),
                    ),
                  ),
                ],
              ),
      ),
    );
    Widget cards(int count, IndexedWidgetBuilder builder) => SliverList.separated(
      itemCount: count,
      itemBuilder: builder,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
    );

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverMainAxisGroup(
        slivers: [
          if (hasDay) ...[
            heading(dayTitle.toUpperCase(), bottom: 12),
            if (featuredCount > 0) cards(featuredCount, featuredBuilder) else SliverToBoxAdapter(child: emptyDay),
          ],
          if (availableCount > 0) ...[
            heading('ALSO AVAILABLE', top: hasDay ? 32 : 0, bottom: 12, action: onAllWorkouts),
            cards(availableCount, availableBuilder),
          ],
        ],
      ),
    );
  }
}

@Preview(name: 'Workout section')
Widget homeWorkoutSectionPreview() => Material(
  child: CustomScrollView(
    slivers: [
      HomeWorkoutSections(
        featuredCount: 1,
        availableCount: 1,
        featuredBuilder: (_, _) => const Text('Legs & glutes'),
        availableBuilder: (_, _) => const Text('Upper body push'),
      ),
    ],
  ),
);

class HomeEmptyWorkoutCard extends StatelessWidget {
  const HomeEmptyWorkoutCard({super.key, required this.day, required this.today, this.restDay = false});

  final DateTime day, today;
  final bool restDay;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final weekday = weekdays[day.weekday - 1];
    final message = DateUtils.isSameDay(day, today)
        ? 'Nothing is scheduled for today.'
        : day.isBefore(today)
        ? 'Nothing was logged on $weekday.'
        : restDay
        ? 'We’ll show workouts to pick from on $weekday.'
        : 'Nothing is scheduled for $weekday.';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.bgSecondary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colors.borderMain),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          spacing: 12,
          children: [
            UiKitGradientSurface(
              // The badge sits entirely on the card's solid background.
              blur: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Assets.uikit.iconMoon.svg(
                  width: 20,
                  height: 20,
                  excludeFromSemantics: true,
                  colorFilter: ColorFilter.mode(
                    restDay ? theme.colors.textAccent : theme.colors.textSecondary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(restDay ? 'REST DAY' : 'NO WORKOUT', style: theme.type.h3.main),
                  Text(message, style: theme.type.caption.secondary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'No workout')
Widget homeEmptyWorkoutPreview() => SizedBox(
  width: 361,
  child: HomeEmptyWorkoutCard(day: DateTime(2024, 12, 11), today: DateTime(2024, 12, 12)),
);
