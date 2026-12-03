import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class LoginHeaderSection extends StatelessWidget {
  const LoginHeaderSection({
    super.key,
    this.logo ="",
    required this.title,
    required this.subTitle,
  });

  final String logo, title, subTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Transform.translate(
          offset: Offset(-13, 0),
          child: Image.asset(logo, width: 188,),
        ),
        SizedBox(height: 64,),
        Text(
          title,
          style: AppStyles.style33ExtraBold
        ),
        SizedBox(height: 4),
        Text(
          subTitle,
          style: AppStyles.style14Regular.copyWith(color: AppColors.skipClr),
        ),
      ],
    );
  }
}