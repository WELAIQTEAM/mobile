import 'package:fitai/features/home/home/home_program_header.dart';
import 'package:flutter/material.dart';

class HomeScreenLayout extends StatelessWidget {
  const HomeScreenLayout({
    super.key,
    required this.insets,
    this.liveBanner,
    required this.calendar,
    required this.workouts,
    required this.onRefresh,
  });
  final EdgeInsets insets;
  final Widget? liveBanner;
  final Widget calendar;
  final List<Widget> workouts;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final scroll = RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: HomeProgramHeader(insets: insets)),
          SliverPadding(
            padding: EdgeInsets.only(left: insets.left, right: insets.right, bottom: insets.bottom + 32),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: calendar),
                ),
                ...workouts,
              ],
            ),
          ),
        ],
      ),
    );
    if (liveBanner == null) return scroll;
    return Stack(
      children: [
        scroll,
        Positioned(top: 0, left: 0, right: 0, child: liveBanner!),
      ],
    );
  }
}
