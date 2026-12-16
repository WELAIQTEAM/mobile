import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/home/new_program/new_program_initial_params.dart';
import 'package:fitai/features/home/new_program/new_program_presentation_view_state.dart';
import 'package:fitai/features/home/new_program/new_program_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class NewProgramPage extends StatefulWidget with HasInitialParams {
  const NewProgramPage({super.key, required this.initialParams});
  @override
  final NewProgramInitialParams initialParams;
  @override
  State<NewProgramPage> createState() => _NewProgramPageState();
}

class _NewProgramPageState extends State<NewProgramPage>
    with ViewModelStateMixinAuto<NewProgramViewState, NewProgramViewModel, NewProgramPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, state) => NewProgramLayout(
      state: state,
      onBack: viewModel.back,
      onSelect: viewModel.select,
      onCopy: viewModel.copyPrompt,
      onOpen: viewModel.openChat,
    ),
  );
}

class NewProgramLayout extends StatelessWidget {
  const NewProgramLayout({
    super.key,
    required this.state,
    required this.onBack,
    required this.onSelect,
    required this.onCopy,
    required this.onOpen,
  });
  final NewProgramViewState state;
  final VoidCallback onBack, onCopy, onOpen;
  final ValueChanged<TrainingGoal> onSelect;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final t = theme.type;
    final other = state.assistant == CoachAssistant.other;
    final action = other ? 'Share prompt' : 'Open ${state.assistant.label}';
    final steps = [
      (action, 'WELAIQ is already connected'),
      ('Paste the prompt', 'Your coach asks a few questions — about 3 min'),
      ('Your program appears here', 'We’ll send a notification when it’s ready'),
    ];
    return UiKitScaffold(
      appBar: UiKitAppBar(
        onBack: onBack,
        backLabel: 'Back',
        toolbarHeight: 64,
        leadingWidth: 76,
        backButton: UiKitGradientSurface(
          blur: false,
          child: IconButton(
            onPressed: onBack,
            tooltip: 'Back',
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            icon: Assets.uikit.chevronRight.svg(width: 24, height: 24),
          ),
        ),
      ),
      bottomActions: UiKitBottomActions(
        child: WorkoutActionButton(label: action, onPressed: onOpen, glowRadius: 14),
      ),
      bodyBuilder: (context, insets) => ListView(
        padding: EdgeInsets.only(
          top: insets.top + 8,
          left: insets.left + 16,
          right: insets.right + 16,
          bottom: insets.bottom + 24,
        ),
        children: [
          Text('NEW PROGRAM · ${state.assistant.label.toUpperCase()}', style: t.overline.accent),
          const SizedBox(height: 4),
          Text('BUILD A NEW PROGRAM', style: t.h1.main),
          const SizedBox(height: 4),
          Text(
            'Your AI coach builds it in a few minutes. It’ll show up here.',
            style: t.bodySmall.secondary,
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: theme.colors.bgSecondary,
              border: Border.all(color: theme.colors.borderMain),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WHAT DO YOU WANT TO TRAIN?', style: t.overline.secondary),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final goal in TrainingGoal.values)
                      Semantics(
                        selected: state.goal == goal,
                        button: true,
                        child: UiKitGradientSurface(
                          blur: false,
                          solidRimColor: state.goal == goal ? theme.colors.borderAccent : null,
                          child: Material(
                            color: state.goal == goal ? theme.colors.bgAccentSubtle : theme.transparent,
                            shape: const StadiumBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => onSelect(goal),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                                child: Text(goal.label, style: state.goal == goal ? t.caption.accent : t.caption.main),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('“${state.prompt}”', style: t.body.main),
                const SizedBox(height: 16),
                WorkoutActionButton(
                  label: state.copied ? 'Copied' : 'Copy prompt',
                  onPressed: onCopy,
                  secondary: true,
                  blur: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('THEN', style: t.overline.secondary),
          const SizedBox(height: 8),
          for (final (index, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: theme.colors.bgAccentSubtle,
                    child: Text('${index + 1}', style: t.body.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(step.$1, style: t.body.main),
                        const SizedBox(height: 2),
                        Text(step.$2, style: t.caption.secondary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Row(
            spacing: 8,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: theme.colors.textSecondary),
                child: const SizedBox.square(dimension: 8),
              ),
              Expanded(child: Text('Waiting for your new program...', style: t.caption.secondary)),
            ],
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'New program', size: Size(393, 852))
Widget newProgramPreview() => NewProgramLayout(
  state: NewProgramPresentationViewState.initial(const NewProgramInitialParams()),
  onBack: () {},
  onCopy: () {},
  onOpen: () {},
  onSelect: (_) {},
);
