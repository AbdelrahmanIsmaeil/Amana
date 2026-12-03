import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ProfileInfo extends StatelessWidget {
  const ProfileInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 43,
          backgroundColor: AppColors.scaffoldClr,
          backgroundImage: AssetImage('assets/images/personal-profile.png'),
        ),
        SizedBox(height: 20),
        Text('Mohamed', style: AppStyles.style24Bold),
        SizedBox(height: 8),
        Text(
          'mohamedahmed@gmail.com',
          style: TextStyle(color: AppColors.textSecondaryClr, fontSize: 16),
        ),
      ],
    );
  }
}