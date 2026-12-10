import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class FirstOpenLayout extends StatelessWidget {
  const FirstOpenLayout({super.key, required this.onGetStarted, required this.onSignIn});

  final VoidCallback? onGetStarted;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitScaffold(
      bottomActions: UiKitBottomActions(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UiKitButton.glowing(label: 'Get started', onPressed: onGetStarted),
            const SizedBox(height: 12),
            UiKitButton(
              variant: UiKitButtonVariant.glass,
              blur: false,
              label: 'I already have an account',
              onPressed: onSignIn,
            ),
          ],
        ),
      ),
      bodyBuilder: (_, insets) => Stack(
        fit: StackFit.expand,
        children: [
          FractionallySizedBox(
            alignment: Alignment.topCenter,
            heightFactor: 620 / 852,
            child: Assets.uikit.welcomeCoach.image(fit: BoxFit.cover, excludeFromSemantics: true),
          ),
          DecoratedBox(decoration: BoxDecoration(gradient: theme.welcomePhotoFade)),
          CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.only(left: insets.left + 16, right: insets.right + 16, top: insets.top + 16),
                sliver: SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ExcludeSemantics(
                            child: Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.colors.bgAccent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('W', style: theme.type.h4.onAccent),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('WELAIQ', style: theme.type.h3.main),
                        ],
                      ),
                      const Spacer(flex: 366),
                      const SizedBox(height: 16),
                      Text('YOUR AI COACH · YOUR GYM', style: theme.type.overline.accent),
                      const SizedBox(height: 4),
                      Text('TRAINING BUILT AROUND YOU', style: theme.type.h1.main),
                      const SizedBox(height: 4),
                      Text(
                        'Connect the AI assistant you already use. It learns your goals, body and equipment — we turn it into a 12-week program.',
                        style: theme.type.bodySmall.secondary,
                      ),
                      const Spacer(flex: 52),
                      const SizedBox(height: 16),
                      SizedBox(height: insets.bottom + 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Welcome', size: Size(393, 852))
Widget welcomePreview() => MaterialApp(
  home: FirstOpenLayout(onGetStarted: () {}, onSignIn: () {}),
);
