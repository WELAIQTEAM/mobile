import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:flutter/material.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_view_model.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_presentation_view_state.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/progress/progress_panels.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/tabs/ui_kit_tabs.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';

class AllExercisesPage extends StatefulWidget with HasInitialParams {
  const AllExercisesPage({super.key, required this.initialParams});
  @override
  final AllExercisesInitialParams initialParams;
  @override
  State<AllExercisesPage> createState() => _AllExercisesPageState();
}

class _AllExercisesPageState extends State<AllExercisesPage>
    with ViewModelStateMixinAuto<AllExercisesViewState, AllExercisesViewModel, AllExercisesPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, s) => AllExercisesLayout(
      state: s,
      onSort: viewModel.selectSort,
      onOpen: viewModel.openExercise,
      onBack: viewModel.closePage,
      onRetry: viewModel.load,
    ),
  );
}

class AllExercisesLayout extends StatelessWidget {
  const AllExercisesLayout({
    super.key,
    required this.state,
    required this.onSort,
    required this.onOpen,
    required this.onBack,
    required this.onRetry,
    this.imageFor,
  });
  final AllExercisesViewState state;
  final ValueChanged<ExerciseSort> onSort;
  final ValueChanged<ExerciseProgress> onOpen;
  final VoidCallback onBack, onRetry;
  final ImageProvider? Function(ExerciseProgress)? imageFor;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final bar = progressDetailAppBar(context, 'ALL EXERCISES', onBack, transparent: true);
    return UiKitScaffold(
      backgroundColor: t.colors.bgMain,
      appBar: PreferredSize(
        preferredSize: bar.preferredSize,
        child: ClipRect(
          child: Stack(fit: StackFit.expand, children: [const ProgressBackdrop(), bar]),
        ),
      ),
      bodyBuilder: (_, insets) => Stack(
        children: [
          const ProgressBackdrop(),
          CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.only(
                  top: insets.top + 8,
                  left: insets.left + 16,
                  right: insets.right + 16,
                  bottom: 16,
                ),
                sliver: SliverToBoxAdapter(
                  child: UiKitTabs<ExerciseSort>(
                    items: const {ExerciseSort.alphabetical: 'A–Z', ExerciseSort.improved: 'Most improved'},
                    selected: state.sort,
                    onSelected: onSort,
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.only(left: insets.left + 16, right: insets.right + 16, bottom: insets.bottom + 16),
                sliver: state.items.isEmpty
                    ? SliverToBoxAdapter(
                        child: state.loaded
                            ? Text('No exercises this period.', style: t.type.bodySmall.secondary)
                            : const SizedBox.shrink(),
                      )
                    : DecoratedSliver(
                        decoration: BoxDecoration(
                          color: t.colors.bgSecondary,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: t.colors.borderMain),
                        ),
                        sliver: SliverPadding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          sliver: SliverList.separated(
                            itemCount: state.items.length,
                            separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: t.colors.borderMain),
                            itemBuilder: (_, index) {
                              final e = state.items[index];
                              return Material(
                                key: ValueKey(e.id),
                                type: MaterialType.transparency,
                                clipBehavior: index == 0 || index == state.items.length - 1
                                    ? Clip.antiAlias
                                    : Clip.none,
                                borderRadius: BorderRadius.vertical(
                                  top: index == 0 ? const Radius.circular(20) : Radius.zero,
                                  bottom: index == state.items.length - 1 ? const Radius.circular(20) : Radius.zero,
                                ),
                                child: ProgressExerciseRow(
                                  exercise: e,
                                  isRecord: state.recordExerciseIds.contains(e.id),
                                  image: imageFor?.call(e),
                                  onTap: () => onOpen(e),
                                  showUnchanged: true,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              ),
              if (state.failed)
                SliverToBoxAdapter(
                  child: TextButton(onPressed: onRetry, child: const Text('Retry')),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
