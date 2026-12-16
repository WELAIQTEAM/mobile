import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/onboarding/widgets/coach_step_layout.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class CoachSelectionLayout extends StatelessWidget {
  const CoachSelectionLayout({
    super.key,
    required this.onConnect,
    required this.onBack,
  });
  final ValueChanged<CoachAssistant> onConnect;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    const steps = ['Connect', 'Chat ~3 min', 'Get your plan'];
    return CoachStepLayout(
      onBack: onBack,
      onAction: null,
      actionVariant: UiKitButtonVariant.text,
      step: 'Step 2 of 3 · the key step',
      title: 'Connect your AI coach',
      description: 'Your AI assistant asks a few questions and builds your program here.',
      action: 'I don’t use an AI assistant',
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
                    AssistantRow(assistant: option, onConnect: () => onConnect(option)),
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

class AssistantRow extends StatelessWidget {
  const AssistantRow({
    super.key,
    this.subtitle,
    this.connected = false,
    required this.assistant,
    required this.onConnect,
  });
  final CoachAssistant assistant;
  final Widget? subtitle;
  final bool connected;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final other = assistant == CoachAssistant.other;
    return InkWell(
      onTap: onConnect,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: other ? theme.colors.bgAccentSubtle : theme.colors.bgControl,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: other
                    ? Assets.uikit.iconActivePlus.svg(
                        width: 18,
                        height: 18,
                        colorFilter: ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn),
                      )
                    : Text(assistant.label[0], style: theme.type.body.main),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(assistant.label, style: theme.type.body.main),
                  if (subtitle != null)
                    subtitle!
                  else if (other)
                    Text('Any assistant that supports MCP', style: theme.type.caption.secondary),
                ],
              ),
            ),
            if (other || connected)
              Assets.uikit.iconWorkoutChevron.svg(
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(theme.colors.textSecondary, BlendMode.srcIn),
              )
            else
              UiKitButton(
                label: 'Connect',
                size: UiKitButtonSize.small,
                width: UiKitButtonWidth.content,
                minimumWidth: 86,
                variant: UiKitButtonVariant.secondary,
                blur: false,
                onPressed: onConnect,
              ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Choose an AI assistant', size: Size(393, 852))
Widget coachSelectionPreview() => MaterialApp(
  home: CoachSelectionLayout(
    onConnect: (_) {},
    onBack: () {},
  ),
);
