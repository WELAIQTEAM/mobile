import 'package:fitai/core/presentation/scroll_title_observer.dart';
import 'package:fitai/features/home/home/home_program_header.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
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
  Widget build(BuildContext context) => ScrollTitleObserver(
    topInset: insets.top,
    builder: (titleKey, showToolbar) => Stack(
      fit: StackFit.expand,
      children: [
        RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: HomeProgramHeader(insets: insets, titleKey: titleKey),
              ),
              SliverPadding(
                padding: EdgeInsets.only(left: insets.left, right: insets.right),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: calendar),
                    ),
                    ...workouts,
                    SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 32)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder<bool>(
            valueListenable: showToolbar,
            builder: (_, visible, toolbar) => visible ? toolbar! : const SizedBox.shrink(),
            child: SizedBox(
              height: insets.top + kToolbarHeight,
              child: UiKitAppBar(
                showBack: false,
                onBack: null,
                tinted: true,
                title: Text('FULL BODY STRENGTH', style: UiKitTheme.of(context).text.collapsedProgramTitle),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
