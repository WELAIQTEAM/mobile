import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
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
    this.imageFor = _image,
  });

  final String title;
  final WorkoutReorderViewState state;
  final VoidCallback onBack, onSave;
  final ReorderCallback onReorder;
  final void Function(int group, int from, int to) onMoveWithinSuperset;
  final ImageProvider? Function(WorkoutExercise) imageFor;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final labels = [for (final group in state.groups) groupWorkoutExercises(group).first.section];
    final count = state.groups.fold<int>(0, (sum, group) => sum + group.length);
    return PopScope(
      canPop: !state.isSaving,
      child: UiKitScaffold(
        backgroundColor: theme.colors.bgMain,
        appBar: UiKitAppBar(
          onBack: state.isSaving ? null : onBack,
          toolbarHeight: 68,
          backgroundColor: theme.colors.bgMain,
          leadingWidth: 72,
          titleSpacing: 0,
          backButton: Padding(
            padding: const EdgeInsets.only(left: 4),
            child: SizedBox.square(
              dimension: 44,
              child: UiKitGradientSurface(
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: state.isSaving ? null : onBack,
                  icon: Assets.uikit.iconActiveBack.svg(width: 20, height: 20),
                ),
              ),
            ),
          ),
          backLabel: 'Back',
          title: Text(
            [
              if (title.isNotEmpty) title,
              '$count ${count == 1 ? 'exercise' : 'exercises'}',
            ].join(' · ').toUpperCase(),
            style: theme.type.overline.accent,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        extendBody: true,
        bottomNavigationBar: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(decoration: BoxDecoration(gradient: theme.bottomActionFade)),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 76, bottom: 8),
                child: UiKitButton.glowing(
                  label: 'Save changes',
                  onPressed: state.canSave ? onSave : null,
                  loading: state.isSaving,
                ),
              ),
            ),
          ],
        ),
        bodyBuilder: (context, insets) => ReorderableListView.builder(
          padding: EdgeInsets.only(
            top: insets.top + 4,
            left: insets.left + 16,
            right: insets.right + 16,
            bottom: insets.bottom + 16,
          ),
          buildDefaultDragHandles: false,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('REORDER', style: theme.type.reorderTitle.main),
              const SizedBox(height: 4),
              Text(
                '≡ moves in the workout. Drag the A1 / A2 badge to reorder inside a superset.',
                style: theme.type.caption.main,
              ),
            ],
          ),
          itemCount: state.groups.length,
          onReorderItem: onReorder,
          itemBuilder: (context, index) {
            final group = state.groups[index];
            final section = labels[index];
            final startsSection = index == 0 || labels[index - 1] != section;
            final superset = group.first.planned.supersetId?.isNotEmpty == true;
            final number = state.groups
                .take(index + 1)
                .where((g) => g.first.planned.supersetId?.isNotEmpty == true)
                .length;
            final rounds = group.map((e) => e.planned.sessionSets.length).toSet();
            Widget grip(double width) => SizedBox.square(
              dimension: width,
              child: Center(
                child: Assets.uikit.dragHandle.svg(
                  width: width * .65,
                  colorFilter: ColorFilter.mode(theme.colors.textSecondary, BlendMode.srcIn),
                ),
              ),
            );
            final outer = ReorderableDragStartListener(
              index: index,
              enabled: !state.isSaving,
              child: Semantics(
                label: 'Move in workout',
                child: SizedBox(width: 24, height: 22, child: grip(20)),
              ),
            );
            UiKitOverviewExerciseRow row(int i) {
              final item = group[i];

              final label = '${supersetLetter(number)}${i + 1}';
              Widget inner(Widget child) => _InnerHandle(
                group: group.first.planned.id,
                index: i,
                enabled: !state.isSaving,
                onMove: (from) => onMoveWithinSuperset(index, from, i),
                child: child,
              );
              return UiKitOverviewExerciseRow(
                useOverviewTypography: false,
                startPadding: 12,
                title: item.exercise.name,
                subtitle: plannedExerciseSummary(item.planned, roundsShown: superset && rounds.length == 1),
                image: imageFor(item),
                leading: superset ? inner(UiKitExerciseBadge(label: label)) : null,
                trailing: superset ? inner(grip(16)) : outer,
              );
            }

            return Padding(
              key: ObjectKey(group),
              padding: EdgeInsets.only(
                top: index == 0
                    ? 28
                    : startsSection
                    ? 24
                    : 12,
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
                    UiKitOverviewSuperset(
                      label: [
                        'Superset $number',
                        if (rounds.length == 1 && rounds.first > 0)
                          '${rounds.first} ${rounds.first == 1 ? 'round' : 'rounds'}',
                      ].join(' · '),
                      rows: [for (var i = 0; i < group.length; i++) row(i)],
                      trailing: outer,
                    )
                  else
                    UiKitExerciseCard(row: row(0)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

typedef _DragItem = ({String group, int index});

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _InnerHandle extends StatelessWidget {
  const _InnerHandle({
    required this.group,
    required this.index,
    required this.enabled,
    required this.onMove,
    required this.child,
  });
  final String group;
  final int index;
  final bool enabled;
  final ValueChanged<int> onMove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return DragTarget<_DragItem>(
      onWillAcceptWithDetails: (details) => details.data.group == group && details.data.index != index,
      onAcceptWithDetails: (details) => onMove(details.data.index),
      builder: (context, _, _) => Draggable<_DragItem>(
        data: (group: group, index: index),
        feedback: Material(type: MaterialType.transparency, child: child),
        child: child,
      ),
    );
  }
}

ImageProvider? _image(WorkoutExercise item) {
  final url = item.exercise.imageUrl;
  return url == null || url.isEmpty ? null : CachedNetworkImageProvider(url);
}
