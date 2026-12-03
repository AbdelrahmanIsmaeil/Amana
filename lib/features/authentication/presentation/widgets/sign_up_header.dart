import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class SignUpHeader extends StatelessWidget {
  const SignUpHeader({
    super.key,
    required this.title,
    required this.subTitle,
  });

  final String  title, subTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.whiteClr,
            side: BorderSide(color: AppColors.primaryClr),
          ),
          icon: Icon(Icons.arrow_back, size: 20),
        ),
        SizedBox(height: 30,),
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