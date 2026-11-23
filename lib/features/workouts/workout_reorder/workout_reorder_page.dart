import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/drag/ui_kit_drag_handle_wrapper.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_superset.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutReorderPage extends StatefulWidget with HasInitialParams {
  const WorkoutReorderPage({super.key, required this.initialParams});
  @override
  final WorkoutReorderInitialParams initialParams;
  @override
  State<WorkoutReorderPage> createState() => _WorkoutReorderPageState();
}

class _WorkoutReorderPageState extends State<WorkoutReorderPage>
    with ViewModelStateMixinAuto<WorkoutReorderViewState, WorkoutReorderViewModel, WorkoutReorderPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) {
      final theme = UiKitTheme.of(context);
      return PopScope(
        canPop: !state.isSaving,
        child: UiKitScaffold(
          backgroundColor: theme.background,
          appBar: UiKitAppBar(
            onBack: state.isSaving ? null : viewModel.onTapClose,
            blur: true,
            toolbarHeight: 46,
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(MediaQuery.textScalerOf(context).scale(24) * 32 / 24 + 12),
              child: Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    'Порядок упражнений',
                    style: theme.text.s24Line32.w700.primary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.only(left: 16, top: 12, right: 16, bottom: 16),
            child: UiKitButton.glowing(
              label: 'Сохранить изменения',
              onPressed: state.canSave ? viewModel.save : null,
              loading: state.isSaving,
            ),
          ),
          bodyBuilder: (context, insets) => ReorderableListView.builder(
            padding: EdgeInsets.only(top: insets.top),
            buildDefaultDragHandles: false,
            itemCount: state.groups.length,
            onReorder: viewModel.reorder,
            itemBuilder: (context, index) {
              final group = state.groups[index];
              final isSuperset = group.first.planned.supersetId?.isNotEmpty == true;
              return Padding(
                key: ValueKey(
                  isSuperset ? 'superset:${group.first.planned.supersetId}' : 'exercise:${group.first.planned.id}',
                ),
                padding: const EdgeInsets.only(bottom: 8),
                child: ReorderableDragStartListener(
                  index: index,
                  enabled: !state.isSaving,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: state.isSaving ? null : () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: isSuperset
                            ? UiKitSuperset(
                                label: 'Суперсет',
                                onSwap: state.isSaving
                                    ? null
                                    : (itemIndex) => viewModel.swapSupersetExercises(index, itemIndex),
                                items: [
                                  for (final item in group)
                                    UiKitSupersetItemData(
                                      id: item.planned.id,
                                      title: item.exercise.name,
                                      subtitle: '',
                                      image: _image(item),
                                    ),
                                ],
                              )
                            : UiKitDragHandleWrapper(
                                child: UiKitExerciseItem(
                                  title: group.first.exercise.name,
                                  subtitle: '',
                                  image: _image(group.first),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  );
}

ImageProvider? _image(WorkoutExercise item) {
  final url = item.exercise.imageUrl;
  return url == null || url.isEmpty ? null : CachedNetworkImageProvider(url);
}
