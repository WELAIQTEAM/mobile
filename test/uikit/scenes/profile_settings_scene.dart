import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'dart:async';
import 'package:fitai/features/profile/profile/profile_layout.dart';
import 'package:fitai/features/profile/settings/profile_confirmation_sheet.dart';
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/features/profile/settings/profile_settings_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'profile_scene.dart';

const profileSettingsSize = Size(393, 852);
const profileSettingsScenes = [
  'edit',
  'program',
  'reminders',
  'membership',
  'privacy',
  'units',
  'agents',
  'logout',
  'delete',
];
Widget profileSettingsScene(String scene, ImageProvider photo) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
    child: Navigator(
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (context) {
          if (scene == 'logout') return profileScene(photo);
          return ProfileSettingsLayout(
            section: scene == 'delete' ? ProfileSection.privacy : ProfileSection.values.byName(scene),
            onBack: () {},
            onDelete: () => showProfileConfirmation(context, ProfileConfirmation.delete),
            photo: photo,
            name: 'Mark Peterson',
            email: 'mark@mail.com',
            birthday: '12 Mar 1990',
            sex: 'Male',
            height: '180 cm',
            weight: '84 kg',
            program: FutureResult.success(
              TrainingProgram(
                id: 'strength',
                title: 'Full body strength',
                status: 'active',
                startDate: DateTime(2026),
                durationWeeks: 12,
                currentWeek: 1,
                currentPhase: 1,
                phases: const [
                  (title: 'Adaptation', durationWeeks: 4),
                  (title: 'Build', durationWeeks: 4),
                  (title: 'Peak', durationWeeks: 4),
                ],
                weekdays: const [1, 3, 5],
                counts: (total: 36, finished: 0, skipped: 0),
              ),
            ),
            subscription: 'Yearly · £59.99 · renews 12 Oct 2027',
            connectedAgent: 'ChatGPT',
            agentUpdate: '● Active · last update 2 days ago',
          );
        },
      ),
    ),
  ),
);
Future<void> prepareProfileSheet(WidgetTester tester, String scene) async {
  if (scene != 'delete' && scene != 'logout') return;
  if (scene == 'delete') {
    await tester.tap(find.text('Delete account'));
  } else {
    final context = tester.element(find.byType(ProfileLayout));
    unawaited(showProfileConfirmation(context, ProfileConfirmation.logout));
  }
  await tester.pumpAndSettle();
}
