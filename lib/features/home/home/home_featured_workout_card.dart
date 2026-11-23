import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class HomeFeaturedWorkoutCard extends StatelessWidget {
  const HomeFeaturedWorkoutCard({
    super.key,
    required this.tag,
    required this.title,
    required this.summary,
    required this.exercises,
    required this.actionLabel,
    required this.onPressed,
  });

  final String tag;
  final String title;
  final String summary;
  final List<({String name, String? detail})> exercises;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitGlassPanel.frosted(
      radius: 28,
      innerShadow: const BoxShadow(color: Color(0x33FFFFFF), offset: Offset(0, 1), blurRadius: 1),
      shadows: const [BoxShadow(color: Color(0x66000000), offset: Offset(0, 14), blurRadius: 32)],
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(21),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.accent.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  tag,
                  style: theme.text.s10.w600.accent.copyWith(letterSpacing: .6, height: 13 / 10),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: theme.text.s28.w700.primary.copyWith(
                  fontFamily: 'BarlowCondensed',
                  fontFamilyFallback: const ['RobotoCondensed', 'Sora', 'Manrope'],
                  fontWeight: FontWeight.w800,
                  fontSize: 44,
                  height: 1,
                  color: Colors.white,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                summary,
                style: theme.text.s12.w400.secondary.copyWith(height: 15 / 12, letterSpacing: 0),
              ),
              if (exercises.isNotEmpty) ...[
                const SizedBox(height: 18),
                for (var index = 0; index < exercises.length; index++)
                  Container(
                    decoration: BoxDecoration(
                      border: index == 0 ? null : const Border(top: BorderSide(color: Color(0x14FFFFFF))),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 30,
                          child: Text(
                            '${index + 1}'.padLeft(2, '0'),
                            style: theme.text.s10.w600.accent.copyWith(
                              fontSize: 11,
                              height: 14 / 11,
                              color: theme.accent.withValues(alpha: .9),
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            exercises[index].name,
                            style: theme.text.s14.w600.primary.copyWith(
                              height: 18 / 14,
                              color: Colors.white,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                        if (exercises[index].detail case final detail?) ...[
                          const SizedBox(width: 10),
                          Text(
                            detail,
                            style: theme.text.s12.w400.secondary.copyWith(height: 15 / 12, letterSpacing: 0),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: [BoxShadow(color: theme.accent.withValues(alpha: .45), blurRadius: 8)],
                ),
                child: UiKitButton(
                  label: actionLabel,
                  onPressed: onPressed,
                  leading: Assets.uikit.playTriangle.svg(width: 16, height: 16),
                  leadingSpacing: 8,
                  height: 56,
                  borderRadius: 100,
                  labelStyle: const TextStyle(
                    fontFamily: 'BarlowCondensed',
                    fontFamilyFallback: ['Sora', 'Manrope'],
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    letterSpacing: .4,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
