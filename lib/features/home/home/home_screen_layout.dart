import 'dart:math' as math;

import 'package:fitai/features/home/home/home_collapsing_header.dart';
import 'package:flutter/material.dart';

class HomeScreenLayout extends StatelessWidget {
  const HomeScreenLayout({
    super.key,
    required this.insets,
    required this.calendar,
    required this.workouts,
    required this.onRefresh,
  });
  final EdgeInsets insets;
  final Widget calendar;
  final List<Widget> workouts;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final header = HomeCollapsingHeader(insets: insets);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          header,
          SliverLayoutBuilder(
            builder: (context, constraints) {
              final collapseDistance = constraints.precedingScrollExtent - header.collapsedHeight;
              return SliverPadding(
                padding: EdgeInsets.only(left: insets.left, right: insets.right),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: calendar),
                    ),
                    ...workouts,
                    SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 32)),
                    // Short and empty states still allow the header to collapse completely.
                    SliverLayoutBuilder(
                      builder: (context, tail) => SliverToBoxAdapter(
                        child: SizedBox(
                          height: math.max(
                            0,
                            tail.viewportMainAxisExtent + collapseDistance - tail.precedingScrollExtent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
