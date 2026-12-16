import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/workouts/presentation/planned_set_format.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_view_model.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/statistics/ui_kit_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';

class WorkoutReplaceExercisePage extends StatefulWidget with HasInitialParams {
  const WorkoutReplaceExercisePage({super.key, required this.initialParams});

  @override
  final WorkoutReplaceExerciseInitialParams initialParams;

  @override
  State<WorkoutReplaceExercisePage> createState() => _WorkoutReplaceExercisePageState();
}

class _WorkoutReplaceExercisePageState extends State<WorkoutReplaceExercisePage>
    with
        ViewModelStateMixinAuto<
          WorkoutReplaceExerciseViewState,
          WorkoutReplaceExerciseViewModel,
          WorkoutReplaceExercisePage
        > {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) => WorkoutReplaceExerciseLayout(
      state: state,
      onBack: viewModel.onTapClose,
      onSelect: viewModel.select,
      onSearch: viewModel.search,
      onFuture: viewModel.setFuture,
      onSave: viewModel.save,
      onRetry: viewModel.load,
    ),
  );
}

ImageProvider? _image(String? url) => url == null || url.isEmpty ? null : CachedNetworkImageProvider(url);

class WorkoutReplaceExerciseLayout extends StatefulWidget {
  const WorkoutReplaceExerciseLayout({
    super.key,
    required this.state,
    required this.onBack,
    required this.onSearch,
    required this.onSelect,
    required this.onFuture,
    required this.onSave,
    required this.onRetry,
    this.image = _image,
  });
  final WorkoutReplaceExerciseViewState state;
  final VoidCallback onBack, onSave, onRetry;
  final ValueChanged<String> onSearch, onSelect;
  final ValueChanged<bool> onFuture;
  final ImageProvider? Function(String?) image;
  @override
  State<WorkoutReplaceExerciseLayout> createState() => _WorkoutReplaceExerciseLayoutState();
}

class _WorkoutReplaceExerciseLayoutState extends State<WorkoutReplaceExerciseLayout> {
  late final _controller = TextEditingController(text: widget.state.query);
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final type = theme.type;
    final current = state.exercise;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final searching = state.query.trim().isNotEmpty;
    final items = state.alternatives;
    final back = state.isSaving ? null : widget.onBack;
    final title = current?.exercise.name ?? '';
    final sets = current?.planned.sessionSets;
    final summary = searching && sets != null && sets.isNotEmpty
        ? '${sets.length} ${sets.length == 1 ? 'set' : 'sets'} · ${plannedSetTarget(sets.first)}'
        : '';
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(32),
      borderSide: BorderSide(color: colors.borderMain),
    );
    return PopScope(
      canPop: !state.isSaving,
      child: UiKitScaffold(
        appBar: UiKitAppBar(
          onBack: back,
          backButton: UiKitIconButton(
            iconAsset: Assets.uikit.chevronRight.path,
            label: 'Back',
            onPressed: back,
            dimension: 44,
            blur: false,
          ),
          leadingWidth: 72,
          titleSpacing: 0,
          toolbarHeight: (MediaQuery.textScalerOf(context).scale(64) + 16).clamp(88.0, double.infinity),
          backgroundColor: colors.bgMain,
          title: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox.square(
                    dimension: 72,
                    child: switch (widget.image(current?.exercise.imageUrl)) {
                      final image? => Image(
                        image: image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(color: colors.bgSecondary),
                      ),
                      null => ColoredBox(color: colors.bgSecondary),
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        ['Replace', ?state.groupLabel].join(' · ').toUpperCase(),
                        style: type.overline.accent,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(title.toUpperCase(), style: type.h2.main, maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (summary.isNotEmpty)
                        Text(summary, style: type.caption.secondary, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Toggling bottomActions would remount the focused search field.
        extendBody: true,
        bottomNavigationBar: keyboard
            ? null
            : UiKitBottomActions(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 24,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('Use in future workouts too', style: type.body.main)),
                        CupertinoSwitch(
                          value: state.useInFutureWorkouts,
                          activeTrackColor: colors.bgAccent,
                          inactiveTrackColor: colors.bgControlStrong,
                          onChanged: state.isSaving ? null : widget.onFuture,
                        ),
                      ],
                    ),
                    UiKitButton(
                      label: 'Replace',
                      onPressed: state.selectedId == null || state.isSaving ? null : widget.onSave,
                    ),
                  ],
                ),
              ),
        bodyBuilder: (context, insets) => ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            left: 16 + insets.left,
            right: 16 + insets.right,
            top: insets.top + 16,
            bottom: insets.bottom + 16,
          ),
          children: [
            TextField(
              controller: _controller,
              onChanged: widget.onSearch,
              enabled: !state.isSaving,
              textInputAction: TextInputAction.done,
              style: type.bodySmall.main,
              cursorColor: colors.textAccent,
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: colors.bgControl,
                enabledBorder: border,
                focusedBorder: border.copyWith(borderSide: BorderSide(color: colors.borderAccent, width: 1.5)),
                border: border,
                hintText: 'Search all exercises',
                hintStyle: type.bodySmall.secondary,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                prefixIconConstraints: const BoxConstraints.tightFor(width: 41, height: 44),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Icon(Icons.search, size: 19, color: colors.textSecondary),
                ),
                suffixIconConstraints: const BoxConstraints.tightFor(width: 48, height: 44),
                suffixIcon: state.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: Icon(Icons.close, size: 16, color: colors.textSecondary),
                        onPressed: () {
                          _controller.clear();
                          widget.onSearch('');
                        },
                      ),
              ),
            ),
            const SizedBox(height: 24),
            if (state.hasError)
              TextButton(onPressed: widget.onRetry, child: const Text('Could not load alternatives. Retry'))
            else if (!state.isLoading) ...[
              if (searching) ...[
                Text('${items.length} ${items.length == 1 ? 'RESULT' : 'RESULTS'}', style: type.overline.secondary),
                const SizedBox(height: 8),
                ..._rows(items, searching: true),
              ] else if (items.isNotEmpty) ...[
                Text('BEST MATCH', style: type.overline.secondary),
                const SizedBox(height: 8),
                UiKitPanel(child: Column(children: _rows([items.first]))),
                if (items.length > 1) ...[
                  const SizedBox(height: 24),
                  Text('SIMILAR · FITS YOUR EQUIPMENT', style: type.overline.secondary),
                  const SizedBox(height: 8),
                  UiKitPanel(child: Column(children: _rows(items.skip(1)))),
                ],
              ],
              if (items.isEmpty)
                Text(searching ? 'No exercises found' : 'No alternatives available', style: type.body.secondary),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _rows(Iterable<CatalogExerciseAlternative> items, {bool searching = false}) {
    final theme = UiKitTheme.of(context);
    return [
      for (final (index, item) in items.indexed) ...[
        if (index > 0) Divider(height: 1, thickness: 1, color: theme.colors.borderMain),
        Semantics(
          selected: widget.state.selectedId == item.id,
          button: true,
          child: InkWell(
            onTap: widget.state.isSaving
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    widget.onSelect(item.id);
                  },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: searching ? 0 : 13, vertical: 10.5),
              child: UiKitExerciseItem(
                title: item.name,
                subtitle: item.subtitle,
                image: widget.image(item.imageUrl),
                imageSize: 56,
                imageRadius: 16,
                imageSpacing: 14,
                subtitleSpacing: 2,
                subtitleStyle: theme.type.caption.secondary,
                titleStyle: widget.state.selectedId == item.id ? theme.type.body.accent : theme.type.body.main,
                trailing: widget.state.selectedId == item.id
                    ? Icon(Icons.check, size: 18, color: theme.colors.textAccent)
                    : null,
              ),
            ),
          ),
        ),
      ],
    ];
  }
}
