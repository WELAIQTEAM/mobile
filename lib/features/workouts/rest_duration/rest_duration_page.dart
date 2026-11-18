import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/presentation/rest_duration_format.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_presentation_view_state.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_view_model.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class RestDurationPage extends StatefulWidget with HasInitialParams {
  const RestDurationPage({super.key, required this.initialParams});

  @override
  final RestDurationInitialParams initialParams;

  @override
  State<RestDurationPage> createState() => _RestDurationPageState();
}

class _RestDurationPageState extends State<RestDurationPage>
    with ViewModelStateMixinAuto<RestDurationViewState, RestDurationViewModel, RestDurationPage> {
  static const _stepSeconds = 5;
  static const _optionCount = 121;
  static const _itemHeight = 56.0;
  late final ScrollController _scrollController;
  late final bool _hasCustomDuration;

  @override
  void initState() {
    super.initState();
    final seconds = widget.initialParams.initialDuration.inSeconds;
    _hasCustomDuration = seconds % _stepSeconds != 0 || seconds >= _optionCount * _stepSeconds;
    final selectedIndex = _hasCustomDuration ? _optionCount : seconds ~/ _stepSeconds;
    _scrollController = ScrollController(initialScrollOffset: selectedIndex * _itemHeight);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => stateObserver(builder: (context, state) {
    final theme = UiKitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: UiKitBottomSheetSurface(
        color: theme.menuSheetSurface,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const UiKitBottomSheetHandle(),
              Text('ТАЙМЕР ОТДЫХА ДЛЯ:', style: theme.text.s14Line24.w400.secondary),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(state.exerciseName, textAlign: TextAlign.center, style: theme.text.s24Line32.w700.primary),
              ),
              const SizedBox(height: 36),
              SizedBox(
                height: 192,
                child: Material(
                  color: Colors.transparent,
                  child: ListView.separated(
                    controller: _scrollController,
                    padding: EdgeInsets.zero,
                    itemCount: _optionCount + (_hasCustomDuration ? 1 : 0),
                    separatorBuilder: (_, _) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(height: 0, thickness: 0.4, color: theme.surface),
                    ),
                    itemBuilder: (context, index) {
                      final duration = index == _optionCount
                          ? widget.initialParams.initialDuration
                          : Duration(seconds: index * _stepSeconds);
                      final selected = duration == state.selectedDuration;
                      return SizedBox(
                        height: _itemHeight,
                        child: InkWell(
                          onTap: () => viewModel.selectDuration(duration),
                          child: Center(
                            child: Text(
                              formatRestDuration(duration),
                              style: theme.text.s16.w400.secondary.copyWith(color: selected ? theme.success : theme.textMuted),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: UiKitButton(label: 'Готово', onPressed: viewModel.save),
              ),
            ],
          ),
        ),
      ),
    );
  });
}
