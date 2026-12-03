import 'package:amana/features/authentication/presentation/screens/sign_up_screen.dart';
import 'package:amana/features/onboarding/presentation/widgets/custom_elevated_button.dart';
import 'package:amana/features/onboarding/presentation/widgets/custom_indicator.dart';
import 'package:amana/features/onboarding/presentation/widgets/onbaording_text_section.dart';
import 'package:amana/features/onboarding/presentation/widgets/onboarding_img_section.dart';
import 'package:flutter/material.dart';

class CustomScreenOnboarding extends StatefulWidget {
  const CustomScreenOnboarding({super.key});

  @override
  State<CustomScreenOnboarding> createState() => _CustomScreenOnboardingState();
}

class _CustomScreenOnboardingState extends State<CustomScreenOnboarding> {
  PageController onboardingCTR = PageController();
  int index = 0;
  @override
  void dispose() {
    onboardingCTR.dispose();
    super.dispose();
  }
final titles = [
  "Lost something?\nLet hope find you",
  "Found something?\nPass on the good",
  "Back where\nit belongs",
];

final subTitles = [
  "From everyday essentials to little treasures,\n your next reunion starts here",
  "A small act of kindness can bring\n something precious back home",
  "Verify the details, connect safely,\n and turn a little trust into a happy ending",
];
  final double cardHeight = 360;

@override
Widget build(BuildContext context) {
  return SafeArea(
    bottom: false,
    child: Stack(
      children: [
        PageView(
          controller: onboardingCTR,
          onPageChanged: (value) {
            setState(() {
              index = value;
            });
          },
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: cardHeight),
              child: OnboardingImgSection(imgPath: 'assets/images/onboarding1.png'),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: cardHeight),
              child: OnboardingImgSection(imgPath: 'assets/images/onboarding2.png'),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: cardHeight),
              child: OnboardingImgSection(imgPath: 'assets/images/onboarding3.png'),
            ),
          ],
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: IgnorePointer(
            child: Container(
              width: double.infinity,
              height: cardHeight,
              padding: EdgeInsets.fromLTRB(24, 32, 24, 30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Column(
                children: [
                  SizedBox(height: 24),
                  OnboardingTextSection(
                    title: titles[index],
                    subTitle: subTitles[index],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIndicator(active: index == 0),
                      SizedBox(width: 5),
                      CustomIndicator(active: index == 1),
                      SizedBox(width: 5),
                      CustomIndicator(active: index == 2),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 42,
          child: CustomElevatedButton(
            text: index == 2 ? "Get Started" : "Next",
            onPressed: () {
              if (index < 2) {
                onboardingCTR.nextPage(
                  duration: Duration(milliseconds: 250),
                  curve: Curves.linear,
                );
              } else {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => SignUpScreen()),
                );
              }
            },
          ),
        ),
      ],
    ),
  );
  }
}