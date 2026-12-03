import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/features/authentication/presentation/screens/sign_up_screen.dart';
import 'package:amana/features/onboarding/presentation/widgets/custom_text_button.dart';
import 'package:flutter/material.dart';

class OnboardingImgSection extends StatelessWidget {
  const OnboardingImgSection({super.key, required this.imgPath});
  final String imgPath;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 80),
          child: Image.asset(
            imgPath,
            width: double.infinity,
            height: 410,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 10,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Image.asset("assets/images/logo.png", width: 180,),
              CustomTextButton(
                text: "skip",
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SignUpScreen(),
                  ),
                ),
                textClr: AppColors.skipClr,
              ),
            ],
          ),
        ),
      ],
    );
  }
}