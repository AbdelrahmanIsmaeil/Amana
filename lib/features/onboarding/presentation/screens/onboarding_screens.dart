import 'package:amana/features/onboarding/presentation/widgets/custom_screen_onboarding.dart';
import 'package:flutter/material.dart';

class OnboardingScreens extends StatelessWidget {
  const OnboardingScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScreenOnboarding()
    );
  }
}