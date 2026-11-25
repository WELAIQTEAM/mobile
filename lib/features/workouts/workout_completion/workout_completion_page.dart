import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_components.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_leave_sheet.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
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
      onClose: viewModel.dismiss,
      onShare: viewModel.share,
      onReview: viewModel.review,
      onCountChanged: viewModel.setCountInStats,
      onSave: viewModel.save,
    ),
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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
    final theme = UiKitTheme.of(context);
    Future<void> confirmClose() async {
      final action = await showWorkoutCompletionLeaveSheet(context);
      if (!context.mounted) return;
      if (action == WorkoutCompletionExit.save) onSave();
      if (action == WorkoutCompletionExit.leave) onClose();
    }

    return PopScope(
      canPop: !state.saving,
      child: UiKitScaffold(
        backgroundColor: theme.workoutHeaderSurface,
        appBar: UiKitAppBar(
          toolbarHeight: 56,
          leadingWidth: 76,
          backgroundColor: theme.workoutHeaderSurface,
          onBack: state.saving ? null : confirmClose,
          backButton: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SizedBox.square(
              dimension: 44,
              child: UiKitGradientSurface(
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: state.saving ? null : confirmClose,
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
                  if (state.eyebrow.isNotEmpty) Text(state.eyebrow.toUpperCase(), style: theme.text.videoEyebrow),
                  Text('WORKOUT COMPLETE', textAlign: TextAlign.center, style: theme.text.completionTitle),
                  if (state.subtitle.isNotEmpty)
                    Text(state.subtitle, textAlign: TextAlign.center, style: theme.text.completionSubtitle),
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
                  UiKitButton.glowing(
                    label: 'Save workout',
                    height: 52,
                    loading: state.saving,
                    onPressed: state.canSave ? onSave : null,
                  ),
                  const SizedBox(height: 12),
                  UiKitButton.glass(label: 'Review & edit log', onPressed: state.saving ? null : onReview),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
