import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_drag_list.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/features/workouts/presentation/planned_set_format.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_overview_superset.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutReorderLayout extends StatelessWidget {
  const WorkoutReorderLayout({
    super.key,
    required this.title,
    required this.state,
    required this.onBack,
    required this.onSave,
    required this.onReorder,
    required this.onMoveWithinSuperset,
    this.onSplit,
    this.onUndo,
    this.imageFor = _image,
  });

  final String title;
  final WorkoutReorderViewState state;
  final VoidCallback onBack, onSave;
  final ReorderCallback onReorder;
  final void Function(int group, int from, int to) onMoveWithinSuperset;
  final void Function(int group, int row)? onSplit;
  final VoidCallback? onUndo;
  final ImageProvider? Function(WorkoutExercise) imageFor;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final sectionText = theme.type.overline.secondary;
    final sectionHeight = MediaQuery.textScalerOf(context).scale(sectionText.fontSize!) * sectionText.height!;
    final labels = [for (final group in state.groups) groupWorkoutExercises(group).first.section];
    final count = state.groups.fold<int>(0, (sum, group) => sum + group.length);
    return PopScope(
      canPop: !state.isSaving,
      child: UiKitScaffold(
        backgroundColor: theme.colors.bgMain,
        appBar: UiKitAppBar(
          onBack: state.isSaving ? null : onBack,
          toolbarHeight: 78,
          backgroundColor: theme.colors.bgMain,
          leadingWidth: 72,
          titleSpacing: 0,
          backButton: Padding(
            padding: const EdgeInsets.only(left: 4),
            child: SizedBox.square(
              dimension: 44,
              child: UiKitGradientSurface(
                blur: false,
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: state.isSaving ? null : onBack,
                  icon: Assets.uikit.iconActiveBack.svg(width: 20, height: 20),
                ),
              ),
            ),
          ),
          backLabel: 'Back',
          title: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                [
                  if (title.isNotEmpty) title,
                  '$count ${count == 1 ? 'exercise' : 'exercises'}',
                ].join(' · ').toUpperCase(),
                style: theme.type.overline.accent,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text('REORDER', style: theme.type.h2.main),
            ],
          ),
        ),
        bottomActions: UiKitBottomActions(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 20, bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.splitMessage case final message?) ...[
                Semantics(
                  liveRegion: true,
                  child: Material(
                    color: theme.colors.bgSecondary,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.colors.borderMain),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Row(
                        children: [
                          Expanded(child: Text(message, style: theme.type.body.main)),
                          InkWell(
                            onTap: onUndo,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                              child: Text('Undo', style: theme.type.body.error),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              UiKitButton.glowing(
                label: 'Save changes',
                onPressed: state.canSave ? onSave : null,
                loading: state.isSaving,
              ),
            ],
          ),
        ),
        bodyBuilder: (context, insets) => WorkoutDragList(
          ids: [
            for (final group in state.groups)
              group.map((e) => e.planned.id).reduce((a, b) => a.compareTo(b) < 0 ? a : b),
          ],
          leadingSpace: (i) => i == 0 || labels[i - 1] != labels[i] ? 28 + sectionHeight : 12,
          padding: EdgeInsets.only(
            top: insets.top,
            left: insets.left + 16,
            right: insets.right + 16,
            bottom: insets.bottom + 16,
          ),
          onReorder: onReorder,
          itemBuilder: (context, index) {
            final group = state.groups[index];
            final section = labels[index];
            final startsSection = index == 0 || labels[index - 1] != section;
            final superset = group.length > 1;
            final number = state.groups.take(index + 1).where((g) => g.length > 1).length;
            final rounds = group.map((e) => e.planned.sessionSets.length).toSet();
            Widget grip(double width, Color color) => SizedBox.square(
              dimension: width,
              child: Center(
                child: Assets.uikit.dragHandle.svg(
                  width: width * .65,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
              ),
            );
            final outer = Semantics(
              label: 'Move in workout',
              child: SizedBox(width: 24, height: 20, child: grip(20, theme.colors.textMain)),
            );
            Widget groupDragArea(Widget child) => _DragArea(index: index, enabled: !state.isSaving, child: child);
            UiKitOverviewExerciseRow row(int i) {
              final item = group[i];

              final label = '${supersetLetter(number)}${i + 1}';
              return UiKitOverviewExerciseRow(
                useOverviewTypography: false,
                title: item.exercise.name,
                subtitle: plannedExerciseSummary(item.planned, roundsShown: superset && rounds.length == 1),
                image: imageFor(item),
                leading: superset ? UiKitExerciseBadge(label: label) : null,
                trailing: superset ? grip(16, theme.colors.textSecondary) : outer,
              );
            }

            return Padding(
              padding: EdgeInsets.only(
                top: startsSection ? 20 : 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (startsSection) ...[
                    Text(
                      (section == 'Main' ? 'Main workout' : section).toUpperCase(),
                      style: theme.type.overline.secondary,
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (superset)
                    _SplittableSuperset(
                      label: [
                        'Superset $number',
                        if (rounds.length == 1 && rounds.first > 0)
                          '${rounds.first} ${rounds.first == 1 ? 'round' : 'rounds'}',
                      ].join(' · '),
                      rows: [for (var i = 0; i < group.length; i++) row(i)],
                      ids: [for (final e in group) e.planned.id],
                      headerBuilder: groupDragArea,
                      enabled: !state.isSaving,
                      onMove: (from, to) => onMoveWithinSuperset(index, from, to),
                      onSplit: onSplit == null ? null : (i) => onSplit!(index, i),
                      trailing: outer,
                    )
                  else
                    groupDragArea(UiKitExerciseCard(row: row(0))),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SplittableSuperset extends StatefulWidget {
  const _SplittableSuperset({
    required this.label,
    required this.rows,
    required this.ids,
    required this.headerBuilder,
    required this.enabled,
    required this.onMove,
    required this.onSplit,
    required this.trailing,
  });
  final String label;
  final List<UiKitOverviewExerciseRow> rows;
  final List<String> ids;
  final Widget Function(Widget) headerBuilder;
  final bool enabled;
  final ReorderCallback onMove;
  final ValueChanged<int>? onSplit;
  final Widget trailing;

  @override
  State<_SplittableSuperset> createState() => _SplittableSupersetState();
}

class _SplittableSupersetState extends State<_SplittableSuperset> {
  int? _hover;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Stack(
      children: [
        Opacity(
          opacity: _hover == null ? 1 : 0,
          child: UiKitOverviewSuperset(
            label: widget.label,
            rows: widget.rows,
            headerBuilder: widget.headerBuilder,
            trailing: widget.trailing,
            rowsBuilder: (rows) => WorkoutDragList(
              inner: true,
              ids: widget.ids,
              leadingSpace: (i) => i == 0 ? 0 : 8,
              onReorder: widget.onMove,
              onSplit: widget.onSplit,
              onSplitHover: (i) => setState(() => _hover = i),
              itemBuilder: (_, i) => Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                child: _DragArea(index: i, enabled: widget.enabled, hasBadge: true, child: rows[i]),
              ),
            ),
          ),
        ),
        if (_hover != null)
          IgnorePointer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WorkoutDropOutline(
                  fill: Colors.transparent,
                  child: UiKitOverviewSuperset(
                    label: widget.label,
                    trailing: widget.trailing,
                    rows: [
                      for (final (i, row) in widget.rows.indexed)
                        if (i != _hover) row,
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text('RELEASE TO SPLIT FROM SUPERSET', style: theme.type.overline.accent),
                const SizedBox(height: 8),
                WorkoutDropOutline(fill: theme.colors.bgAccentSubtle, child: const SizedBox(height: 74)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Separate hit regions let a quick swipe on the body scroll the workout,
/// while the badge and grip keep their immediate drag gesture.
class _DragArea extends StatelessWidget {
  const _DragArea({required this.index, required this.enabled, required this.child, this.hasBadge = false});

  final int index;
  final bool enabled, hasBadge;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    const hitArea = ColoredBox(color: Colors.transparent);
    Widget gripRegion() => SizedBox(
      width: 44,
      child: ReorderableDragStartListener(index: index, child: hitArea),
    );
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasBadge) gripRegion(),
              Expanded(
                child: ReorderableDelayedDragStartListener(index: index, child: hitArea),
              ),
              gripRegion(),
            ],
          ),
        ),
      ],
    );
  }
}

ImageProvider? _image(WorkoutExercise item) {
  final url = item.exercise.imageUrl;
  return url == null || url.isEmpty ? null : CachedNetworkImageProvider(url);
}
