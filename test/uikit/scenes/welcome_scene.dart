import 'package:fitai/features/onboarding/first_open/first_open_layout.dart';
import 'package:flutter/material.dart';

const welcomeSize = Size(393, 852);
Widget welcomeScene() => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
    child: FirstOpenLayout(onGetStarted: () {}, onSignIn: () {}),
  ),
);
