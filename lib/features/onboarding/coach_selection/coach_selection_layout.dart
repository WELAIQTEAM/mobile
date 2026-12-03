import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';
import 'package:fitai/features/onboarding/widgets/coach_step_layout.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class CoachSelectionLayout extends StatelessWidget {
  const CoachSelectionLayout({
    super.key,
    required this.assistant,
    required this.onSelect,
    required this.onConnect,
    required this.onSkip,
    required this.onBack,
  });
  final CoachAssistant assistant;
  final ValueChanged<CoachAssistant> onSelect;
  final VoidCallback onConnect, onSkip, onBack;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    const steps = ['Connect', 'Chat ~3 min', 'Get your plan'];
    return CoachStepLayout(
      onBack: onBack,
      onAction: onConnect,
      onSecondaryAction: onSkip,
      step: 'Step 2 of 3 · the key step',
      title: 'Connect your AI coach',
      description: 'Your AI assistant asks a few questions and builds your program here.',
      action: 'Connect ${assistant.label}',
      secondaryAction: 'I don’t use an AI assistant',
      content: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            for (final (index, label) in steps.indexed)
              Expanded(
                child: CoachPanel(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      spacing: 8,
                      children: [
                        CoachStepBadge(index + 1),
                        Text(label, style: theme.type.caption.main, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text('CHOOSE YOUR ASSISTANT', style: theme.type.overline.secondary),
            CoachPanel(
              ink: true,
              child: Column(
                children: [
                  for (final option in CoachAssistant.values) ...[
                    if (option.index > 0) Divider(height: 1, thickness: 1, color: theme.colors.borderMain),
                    Semantics(
                      selected: assistant == option,
                      button: true,
                      child: InkWell(
                        onTap: () => onSelect(option),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 2,
                                  children: [
                                    Text(
                                      option.label,
                                      style: assistant == option ? theme.type.body.accent : theme.type.body.main,
                                    ),
                                    Text(option.description, style: theme.type.caption.secondary),
                                  ],
                                ),
                              ),
                              if (assistant == option)
                                Assets.uikit.coachSelected.svg(
                                  excludeFromSemantics: true,
                                  colorFilter: ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

@Preview(name: 'Choose an AI assistant', size: Size(393, 852))
Widget coachSelectionPreview() => MaterialApp(
  home: CoachSelectionLayout(
    assistant: CoachAssistant.chatGpt,
    onSelect: (_) {},
    onConnect: () {},
    onSkip: () {},
    onBack: () {},
  ),
);
