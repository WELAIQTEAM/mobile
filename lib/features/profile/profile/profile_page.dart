import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/profile/profile/profile_initial_params.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';
import 'package:fitai/features/profile/profile/profile_view_model.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/shimmer/ui_kit_shimmer.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProfilePage extends StatefulWidget with HasInitialParams {
  const ProfilePage({super.key, required this.initialParams});

  @override
  final ProfileInitialParams initialParams;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with ViewModelStateMixinAuto<ProfileViewState, ProfileViewModel, ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitScaffold(
      backgroundColor: theme.background,
      bodyBuilder: (context, insets) => stateObserver(
        builder: (context, state) => RefreshIndicator.noSpinner(
          onRefresh: viewModel.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              left: insets.left + 16,
              top: insets.top + 20,
              right: insets.right + 16,
              bottom: insets.bottom + 24,
            ),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: theme.surface,
                    child: Icon(Icons.person_outline, color: theme.textSecondary, size: 36),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Text('Профиль', style: theme.text.s20.w700.primary)),
                  IconButton(onPressed: () {}, icon: SvgPicture.asset(Assets.profile.edit.path)),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _measurement(context, 0, 'Рост', '—')),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _measurement(
                      context,
                      1,
                      'Вес',
                      state.profile == null ? '—' : '${state.profile!.weightKg} кг',
                      isLoading: state.isLoading,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: _measurement(context, 2, 'Возраст', '—')),
                ],
              ),
              if (state.hasError && state.profile == null) ...[
                TextButton(onPressed: viewModel.load, child: const Text('Не удалось загрузить профиль. Повторить')),
              ],
              const SizedBox(height: 32),
              _section(
                context,
                'Оборудование и синхронизация',
                _menu(context, [
                  _MenuItem('Моё оборудование', Assets.profile.equipment.path),
                  _MenuItem('Синхронизированные приложения', Assets.profile.sync.path),
                  _MenuItem('AI-агенты', Assets.profile.agents.path),
                ]),
              ),
              const SizedBox(height: 24),
              _section(
                context,
                'Настройки',
                _menu(context, [
                  _MenuItem('Единицы измерения', Assets.profile.units.path, value: 'кг, см'),
                  _MenuItem('Язык', Assets.profile.language.path),
                  _MenuItem('Помощь и поддержка', Assets.profile.support.path),
                  _MenuItem('Конфиденциальность и cookies', Assets.profile.privacy.path),
                ]),
              ),
              const SizedBox(height: 24),
              _section(
                context,
                'Подписка',
                _menu(context, [
                  _MenuItem('Подписка и оплата', Assets.profile.billing.path),
                ]),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: state.isSigningOut ? null : viewModel.signOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.textMuted,
                    side: BorderSide(color: theme.textMuted),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text(state.isSigningOut ? 'Выходим…' : 'Выйти'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _measurement(BuildContext context, int icon, String label, String value, {bool isLoading = false}) {
    final theme = UiKitTheme.of(context);
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: theme.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: ClipRect(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: [-5.69, -44.09, -78.34][icon],
                    top: [-5.56, -7.32, -6.14][icon],
                    child: Assets.profile.measurements.image(
                      width: [110.37, 118.16, 114.18][icon],
                      height: [36.59, 39.31, 38.14][icon],
                      fit: BoxFit.fill,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.text.s12Muted, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (isLoading)
                  const UiKitShimmer(child: UiKitShimmerBlock(width: 40, height: 20))
                else
                  Text(value, style: theme.text.s14.w400.primary, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: UiKitTheme.of(context).text.s16.w700.primary),
      const SizedBox(height: 8),
      child,
    ],
  );

  Widget _menu(BuildContext context, List<_MenuItem> items) {
    final theme = UiKitTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x1FF4A057)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0x1F060A0D), Color(0x1FF4A057)]),
            ),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Divider(height: 1, thickness: 0.4, color: theme.textMuted.withValues(alpha: 0.2)),
                    ),
                  InkWell(
                    onTap: () {},
                    child: SizedBox(
                      height: 47,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            SvgPicture.asset(items[i].icon, width: 24, height: 24),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                items[i].label,
                                style: theme.text.s14.w400.primary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (items[i].value != null) Text(items[i].value!, style: theme.text.s14Muted),
                            const SizedBox(width: 4),
                            Icon(Icons.chevron_right, color: theme.textMuted, size: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.label, this.icon, {this.value});

  final String label;
  final String icon;
  final String? value;
}
