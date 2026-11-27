import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class HomeWorkoutSections extends StatelessWidget {
  const HomeWorkoutSections({
    super.key,
    required this.featuredCount,
    required this.availableCount,
    required this.featuredBuilder,
    required this.availableBuilder,
    required this.onAllWorkouts,
  });

  final int featuredCount;
  final int availableCount;
  final IndexedWidgetBuilder featuredBuilder;
  final IndexedWidgetBuilder availableBuilder;
  final VoidCallback onAllWorkouts;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      if (featuredCount > 0) _WorkoutSection(title: 'TODAY', count: featuredCount, cardBuilder: featuredBuilder),
      if (featuredCount > 0 && availableCount > 0) const SliverToBoxAdapter(child: SizedBox(height: 32)),
      if (availableCount > 0)
        _WorkoutSection(
          title: 'ALSO AVAILABLE',
          count: availableCount,
          cardBuilder: availableBuilder,
          onAllWorkouts: onAllWorkouts,
        ),
    ],
  );
}

class _WorkoutSection extends StatelessWidget {
  const _WorkoutSection({
    required this.title,
    required this.count,
    required this.cardBuilder,
    this.onAllWorkouts,
  });
  final String title;
  final int count;
  final IndexedWidgetBuilder cardBuilder;
  final VoidCallback? onAllWorkouts;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: theme.type.h2.main)),
                  if (onAllWorkouts != null)
                    InkWell(
                      onTap: onAllWorkouts,
                      child: Text('All workouts', style: theme.type.caption.accent),
                    ),
                ],
              ),
            ),
          ),
          SliverList.separated(
            itemCount: count,
            itemBuilder: cardBuilder,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
          ),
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
        onAllWorkouts: () {},
      ),
    ],
  ),
);
