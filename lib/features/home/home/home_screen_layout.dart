import 'package:fitai/features/home/home/home_program_header.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:flutter/material.dart';

class HomeScreenLayout extends StatelessWidget {
  const HomeScreenLayout({
    super.key,
    required this.insets,
    required this.program,
    this.finishedThisWeek = 0,
    this.openPrograms = const [],
    this.onSelectProgram,
    required this.programsLoaded,
    required this.onAddProgram,
    this.liveBanner,
    required this.calendar,
    required this.workouts,
    required this.onRefresh,
  });
  final int finishedThisWeek;
  final EdgeInsets insets;
  final TrainingProgram? program;
  final List<TrainingProgram> openPrograms;
  final ValueChanged<String>? onSelectProgram;
  final bool programsLoaded;
  final VoidCallback onAddProgram;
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
          SliverToBoxAdapter(
            child: HomeProgramHeader(
              insets: insets,
              program: program,
              finishedThisWeek: finishedThisWeek,
              loaded: programsLoaded,
              openPrograms: openPrograms,
              onSelectProgram: onSelectProgram,
              onAdd: onAddProgram,
              hasLiveBanner: liveBanner != null,
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.only(left: insets.left, right: insets.right, bottom: insets.bottom + 32),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: program == null ? 32 : 0, bottom: 32),
                    child: calendar,
                  ),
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
