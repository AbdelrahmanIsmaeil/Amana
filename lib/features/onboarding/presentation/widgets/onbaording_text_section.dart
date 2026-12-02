
import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class OnboardingTextSection extends StatelessWidget {
  const OnboardingTextSection({
    super.key,
    required this.title,
    required this.subTitle,
  });

  final String title;
  final String subTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: AppStyles.style35ExtraBold.copyWith(
            color: AppColors.titleContainerClr,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 16),
        Text(
          subTitle,
          style: AppStyles.style14Regular.copyWith(
            color: AppColors.skipClr,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}