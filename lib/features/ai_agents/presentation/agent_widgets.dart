import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';

String agentDate(DateTime source, {bool time = false}) {
  final date = source.toLocal();
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final day = '${months[date.month - 1]} ${date.day}';
  return time ? "$day, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}" : day;
}

class AgentScaffold extends StatelessWidget {
  const AgentScaffold({
    super.key,
    required this.body,
    this.title,
    this.caption,
    this.back,
    this.primary,
    this.secondary,
    this.onPrimary,
    this.onSecondary,
  });
  final Widget Function(EdgeInsets) body;
  final String? title, caption, primary, secondary;
  final VoidCallback? back, onPrimary, onSecondary;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitScaffold(
      appBar: back == null
          ? null
          : UiKitAppBar(
              onBack: back,
              backLabel: 'Back',
              leadingWidth: 72,
              backButton: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: UiKitIconButton(
                  iconAsset: Assets.uikit.chevronRight.path,
                  label: 'Back',
                  dimension: 44,
                  onPressed: back,
                  blur: false,
                ),
              ),
              titleSpacing: 0,
              toolbarHeight: 76,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Text(caption!.toUpperCase(), style: theme.type.overline.accent),
                  Text(title!.toUpperCase(), style: theme.type.h2.main, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
      bottomActions: primary == null
          ? null
          : UiKitBottomActions(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 12),
              child: RepaintBoundary(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 12,
                  children: [
                    WorkoutActionButton(label: primary!, onPressed: onPrimary, glowRadius: 14),
                    WorkoutActionButton(label: secondary!, onPressed: onSecondary, secondary: true, blur: false),
                  ],
                ),
              ),
            ),
      bodyBuilder: (context, insets) => Stack(
        children: [
          Positioned(
            top: -120,
            right: -170,
            width: 510,
            height: 500,
            child: RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: .5,
                    colors: [theme.colors.bgAccent.withValues(alpha: .10), theme.colors.bgAccent.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            top: back == null ? 0 : insets.top,
            child: body(
              EdgeInsets.only(
                top: back == null ? insets.top + 12 : 6,
                bottom: insets.bottom + 16,
                left: insets.left + 16,
                right: insets.right + 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AgentStatus extends StatelessWidget {
  const AgentStatus(this.label, {super.key, this.active = true});
  final String label;
  final bool active;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final c = theme.colors;
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 12, top: 6, bottom: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: active ? c.bgAccentSubtle : c.bgControl,
        border: Border.all(color: active ? c.borderAccent : c.borderMain),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? c.bgAccent : c.textSecondary,
              boxShadow: active ? [theme.compactAccentGlow] : null,
            ),
          ),
          Flexible(
            child: Text(label.toUpperCase(), style: active ? theme.type.overline.accent : theme.type.overline.main),
          ),
        ],
      ),
    );
  }
}
