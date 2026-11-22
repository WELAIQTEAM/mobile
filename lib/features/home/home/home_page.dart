import 'dart:async';
import 'dart:math' as math;

import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/home/home_collapsing_header.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_summary_card_shimmer.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget with HasInitialParams {
  const HomePage({super.key, required this.initialParams});

  @override
  final HomeInitialParams initialParams;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with WidgetsBindingObserver, ViewModelStateMixinAuto<HomeViewState, HomeViewModel, HomePage> {
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightRefresh();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(tomorrow.difference(now), () {
      if (!mounted) return;
      setState(() {});
      _scheduleMidnightRefresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      _scheduleMidnightRefresh();
    }
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitScaffold(
      backgroundColor: theme.background,
      bodyBuilder: (context, insets) {
        final header = HomeCollapsingHeader(topInset: insets.top);
        return stateObserver(
          builder: (context, state) {
            final recommended = state.workouts
                .where((workout) => DateUtils.isSameDay(workout.scheduledDate, state.selectedDate))
                .toList(growable: false);
            final others = state.workouts
                .where((workout) => !DateUtils.isSameDay(workout.scheduledDate, state.selectedDate))
                .toList(growable: false);
            return RefreshIndicator(
              onRefresh: viewModel.load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: header,
                  ),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'A structured program with exercises and a plan. Follow it weekly and we will tailor it to your progress.',
                            style: theme.text.s14.w400.secondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _sectionTitle('THIS WEEK'),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 76,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemBuilder: (context, index) {
                              final start = state.calendarStart;
                              final date = DateTime(start.year, start.month, start.day + index);
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: _calendarDay(date, state.selectedDate, state.workouts),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                  if (state.isLoading)
                    const SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          children: [UiKitSummaryCardShimmer(), SizedBox(height: 12), UiKitSummaryCardShimmer()],
                        ),
                      ),
                    )
                  else if (state.canRetryLoad)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Could not load workouts', style: theme.text.s14.w400.secondary),
                            TextButton(onPressed: viewModel.load, child: const Text('Retry')),
                          ],
                        ),
                      ),
                    )
                  else if (state.workouts.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverToBoxAdapter(
                        child: Text('No workouts available', style: theme.text.s14.w400.secondary),
                      ),
                    )
                  else ...[
                    if (recommended.isNotEmpty) ...[
                      _workoutSectionLabel('TODAY'),
                      _workoutList(recommended, featured: true),
                      if (others.isNotEmpty) const SliverToBoxAdapter(child: SizedBox(height: 12)),
                    ],
                    if (others.isNotEmpty) ...[
                      _workoutSectionLabel('ALSO AVAILABLE'),
                      _workoutList(others),
                    ],
                  ],
                  SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 24)),
                  SliverLayoutBuilder(
                    builder: (context, constraints) => SliverToBoxAdapter(
                      child: SizedBox(
                        height: math.max(
                          0,
                          constraints.viewportMainAxisExtent +
                              header.maxExtent -
                              header.minExtent -
                              constraints.precedingScrollExtent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: UiKitTheme.of(context).text.s20.w700.primary.copyWith(
      fontFamily: 'BarlowCondensed',
      fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
      fontWeight: FontWeight.w800,
      fontSize: 30,
      height: 1.1,
    ),
  );

  Widget _workoutSectionLabel(String label) => SliverPadding(
    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
    sliver: SliverToBoxAdapter(
      child: Text(
        label,
        style: UiKitTheme.of(context).text.s20.w700.primary.copyWith(
          fontFamily: 'BarlowCondensed',
          fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
          fontWeight: FontWeight.w800,
          fontSize: 30,
          height: 1.1,
        ),
      ),
    ),
  );

  Widget _workoutList(List<WorkoutSummary> workouts, {bool featured = false}) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    sliver: SliverList.builder(
      itemCount: workouts.length,
      itemBuilder: (context, index) => Padding(
        key: ValueKey(workouts[index].id),
        padding: const EdgeInsets.only(bottom: 12),
        child: _workoutCard(workouts[index], featured: featured),
      ),
    ),
  );

  Widget _calendarDay(DateTime date, DateTime selected, List<WorkoutSummary> workouts) {
    final theme = UiKitTheme.of(context);
    final active = DateUtils.isSameDay(date, selected);
    final hasWorkout = workouts.any((item) => DateUtils.isSameDay(item.scheduledDate, date));
    return Semantics(
      button: true,
      selected: active,
      hint: DateUtils.isSameDay(date, DateTime.now()) ? 'Today' : null,
      child: Container(
        width: 44,
        decoration: BoxDecoration(
          color: active ? theme.accent : const Color(0xFF0D171D),
          borderRadius: BorderRadius.circular(24),
          boxShadow: active ? [BoxShadow(color: theme.accent.withValues(alpha: .4), blurRadius: 16)] : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => viewModel.selectDate(date),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _weekday(date).toUpperCase(),
                  style: theme.text.s10.w400.primary.copyWith(color: active ? Colors.black : theme.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  '${date.day}',
                  style: theme.text.s20.w700.primary.copyWith(
                    fontFamily: 'BarlowCondensed',
                    fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                    height: 1,
                    color: active ? Colors.black : Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasWorkout ? (active ? Colors.black : theme.accent) : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _workoutCard(WorkoutSummary workout, {required bool featured}) {
    final theme = UiKitTheme.of(context);
    if (featured) return _featuredWorkoutCard(workout);
    return UiKitGlassPanel(
      tint: const Color(0x66000000),
      borderColor: const Color(0x80FFFFFF),
      child: InkWell(
        onTap: () => _openWorkout(workout),
        child: Padding(
          padding: const EdgeInsets.only(left: 18, top: 14, right: 12, bottom: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.scheduledDate == null ? 'UNSCHEDULED' : _weekday(workout.scheduledDate!).toUpperCase(),
                      style: theme.text.s10.w400.accent,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      workout.title.toUpperCase(),
                      style: theme.text.s20.w700.primary.copyWith(
                        fontFamily: 'BarlowCondensed',
                        fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${workout.exercises.length} ${_exerciseLabel(workout.exercises.length)}',
                      style: theme.text.s12.w400.secondary,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featuredWorkoutCard(WorkoutSummary workout) {
    final theme = UiKitTheme.of(context);
    final weekday = workout.scheduledDate == null ? 'UNSCHEDULED' : _weekday(workout.scheduledDate!).toUpperCase();
    return UiKitGlassPanel(
      radius: 28,
      tint: const Color(0x66000000),
      borderColor: const Color(0x80FFFFFF),
      child: InkWell(
        onTap: () => _openWorkout(workout),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.accent.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  '$weekday · RECOMMENDED',
                  style: theme.text.s10.w600.accent.copyWith(letterSpacing: .6, height: 1.2),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                workout.title.toUpperCase(),
                style: theme.text.s28.w700.primary.copyWith(
                  fontFamily: 'BarlowCondensed',
                  fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
                  fontWeight: FontWeight.w800,
                  fontSize: 44,
                  height: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${workout.exercises.length} ${_exerciseLabel(workout.exercises.length)}',
                style: theme.text.s12.w400.secondary,
              ),
              if (workout.exercises.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (var index = 0; index < workout.exercises.length; index++)
                  Container(
                    decoration: BoxDecoration(
                      border: index == 0 ? null : const Border(top: BorderSide(color: Color(0x14FFFFFF))),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 30,
                          child: Text(
                            '${index + 1}'.padLeft(2, '0'),
                            style: theme.text.s10.w600.accent.copyWith(fontSize: 11),
                          ),
                        ),
                        Expanded(child: Text(workout.exercises[index].name, style: theme.text.s14.w600.primary)),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: [BoxShadow(color: theme.accent.withValues(alpha: .45), blurRadius: 12)],
                ),
                child: UiKitButton(
                  label: 'VIEW WORKOUT',
                  onPressed: () => _openWorkout(workout),
                  leading: const Icon(Icons.play_arrow),
                  height: 56,
                  borderRadius: 100,
                  labelStyle: const TextStyle(
                    fontFamily: 'BarlowCondensed',
                    fontFamilyFallback: ['Sora', 'Manrope'],
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    letterSpacing: .4,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openWorkout(WorkoutSummary workout) {
    if (workout.status == 'finished') {
      viewModel.openCompletedWorkout(workout.id);
    } else {
      viewModel.openWorkout(workout.id);
    }
  }

  String _exerciseLabel(int count) => count == 1 ? 'exercise' : 'exercises';

  String _weekday(DateTime date) => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1];
}
