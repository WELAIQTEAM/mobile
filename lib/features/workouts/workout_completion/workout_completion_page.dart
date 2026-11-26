import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_components.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';

class WorkoutCompletionPage extends StatefulWidget with HasInitialParams {
  const WorkoutCompletionPage({super.key, required this.initialParams});
  @override
  final WorkoutCompletionInitialParams initialParams;
  @override
  State<WorkoutCompletionPage> createState() => _WorkoutCompletionPageState();
}

class _WorkoutCompletionPageState extends State<WorkoutCompletionPage>
    with ViewModelStateMixinAuto<WorkoutCompletionViewState, WorkoutCompletionViewModel, WorkoutCompletionPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) => WorkoutCompletionLayout(
      state: state,
      onClose: viewModel.requestExit,
      onShare: viewModel.share,
      onReview: viewModel.review,
      onCountChanged: viewModel.setCountInStats,
      onSave: viewModel.save,
    ),
  );
}

class WorkoutCompletionLayout extends StatelessWidget {
  const WorkoutCompletionLayout({
    super.key,
    required this.state,
    required this.onClose,
    required this.onShare,
    required this.onReview,
    required this.onCountChanged,
    required this.onSave,
  });
  final ValueChanged<bool> onCountChanged;
  final ValueChanged<Rect> onShare;
  final WorkoutCompletionViewState state;
  final VoidCallback onClose, onReview, onSave;
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !state.saving) onClose();
      },
      child: UiKitScaffold(
        backgroundColor: WorkoutColors.header,
        appBar: UiKitAppBar(
          toolbarHeight: 56,
          leadingWidth: 76,
          backgroundColor: WorkoutColors.header,
          onBack: state.saving ? null : onClose,
          backButton: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SizedBox.square(
              dimension: 44,
              child: UiKitGradientSurface(
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: state.saving ? null : onClose,
                  icon: const Icon(Icons.close, size: 16),
                ),
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox.square(
                dimension: 44,
                child: UiKitGradientSurface(
                  child: Builder(
                    builder: (anchor) => IconButton(
                      tooltip: 'Share workout',
                      onPressed: !state.canSave
                          ? null
                          : () {
                              final box = anchor.findRenderObject() as RenderBox;
                              onShare(box.localToGlobal(Offset.zero) & box.size);
                            },
                      icon: const Icon(Icons.ios_share, size: 18),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bodyBuilder: (context, insets) => ListView(
          padding: EdgeInsets.only(
            top: insets.top,
            left: insets.left,
            right: insets.right,
            bottom: insets.bottom + 24,
          ),
          children: [
            CompletionRing(done: state.done, total: state.total),
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 28),
              child: Column(
                spacing: 6,
                children: [
                  if (state.eyebrow.isNotEmpty) Text(state.eyebrow.toUpperCase(), style: WorkoutText.finishEyebrow),
                  Text('WORKOUT COMPLETE', textAlign: TextAlign.center, style: WorkoutText.completionTitle),
                  if (state.subtitle.isNotEmpty)
                    Text(state.subtitle, textAlign: TextAlign.center, style: WorkoutText.finishDescription),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CompletionMetrics(time: state.time, volume: state.volume, reps: state.reps),
                  if (state.bests.isNotEmpty) ...[const SizedBox(height: 32), CompletionRecords(records: state.bests)],
                  if (state.muscles.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    CompletionMuscles(muscles: state.muscles),
                  ],
                  const SizedBox(height: 52),
                  CompletionStatsToggle(value: state.countInStats, onChanged: state.saving ? null : onCountChanged),
                  const SizedBox(height: 24),
                  WorkoutActionButton(
                    glowRadius: 24,
                    label: 'Save workout',
                    height: 52,
                    loading: state.saving,
                    onPressed: state.canSave ? onSave : null,
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: WorkoutColors.panel,
                    shape: const StadiumBorder(side: BorderSide(color: WorkoutColors.panelBorder)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: state.canSave ? onReview : null,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Center(child: Text('REVIEW & EDIT LOG', style: WorkoutText.secondaryAction)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
