import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_components.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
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
      onDiscard: viewModel.discard,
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
    required this.onDiscard,
  });
  final ValueChanged<bool> onCountChanged;
  final ValueChanged<Rect> onShare;
  final WorkoutCompletionViewState state;
  final VoidCallback onClose, onReview, onDiscard;
  @override
  Widget build(BuildContext context) {
    final type = UiKitTheme.of(context).type;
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
                blur: false,
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: state.saving ? null : onClose,
                  icon: const Icon(Icons.close, size: 20),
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
                  blur: false,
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
        extendBody: true,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IgnorePointer(
              child: SizedBox(
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [WorkoutColors.header.withValues(alpha: 0), WorkoutColors.header],
                    ),
                  ),
                ),
              ),
            ),
            ColoredBox(
              color: WorkoutColors.header,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CompletionStatsToggle(value: state.countInStats, onChanged: state.saving ? null : onCountChanged),
                      const SizedBox(height: 20),
                      UiKitButton(
                        glowRadius: 20,
                        label: 'Save workout',
                        height: 52,
                        onPressed: state.canSave ? onClose : null,
                      ),
                      const SizedBox(height: 4),
                      UiKitButton(
                        label: 'Discard workout',
                        variant: UiKitButtonVariant.text,
                        labelStyle: type.h4.error,
                        onPressed: state.canSave ? onDiscard : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bodyBuilder: (context, insets) => SingleChildScrollView(
          padding: EdgeInsets.only(
            top: insets.top,
            left: insets.left,
            right: insets.right,
            bottom: insets.bottom + 8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CompletionRing(done: state.done, total: state.total),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 28),
                child: Column(
                  spacing: 4,
                  children: [
                    if (state.eyebrow.isNotEmpty) Text(state.eyebrow.toUpperCase(), style: type.overline.accent),
                    Text('WORKOUT COMPLETE', textAlign: TextAlign.center, style: type.h1.main),
                    if (state.subtitle.isNotEmpty)
                      Text(state.subtitle, textAlign: TextAlign.center, style: type.bodySmall.secondary),
                  ],
                ),
              ),
              RepaintBoundary(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CompletionMetrics(time: state.time, volume: state.volume, reps: state.reps),
                      const SizedBox(height: 16),
                      _CompletionLog(rows: state.logRows, onTap: state.canSave ? onReview : null),
                      if (state.bests.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        CompletionRecords(records: state.bests),
                      ],
                      if (state.muscles.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        CompletionMuscles(muscles: state.muscles),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionLog extends StatelessWidget {
  const _CompletionLog({required this.rows, required this.onTap});
  final List<({String title, String detail})> rows;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitGradientSurface(
      blur: false,
      radius: 20,
      child: Material(
        color: theme.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(left: 21, right: 21, top: 21, bottom: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('WORKOUT LOG', style: theme.type.overline.accent),
                          const SizedBox(height: 4),
                          Text('Tap to check weights and reps', style: theme.type.caption.secondary),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 20, color: theme.colors.textSecondary),
                  ],
                ),
                const SizedBox(height: 8),
                for (final (index, row) in rows.take(3).indexed) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          child: Text((index + 1).toString().padLeft(2, '0'), style: theme.type.caption.secondary),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(row.title, style: theme.type.body.main)),
                        const SizedBox(width: 8),
                        Text(row.detail, style: theme.type.caption.secondary),
                      ],
                    ),
                  ),
                  if (index + 1 < rows.length) Divider(height: 1, color: theme.colors.borderMain),
                ],
                if (rows.length > 3)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      '${rows.length - 3} more ${rows.length == 4 ? "exercise" : "exercises"}',
                      style: theme.type.body.secondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
