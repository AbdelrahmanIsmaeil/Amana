import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileInfo extends StatelessWidget {
  const ProfileInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Column(
      children: [
        CircleAvatar(
          radius: 43,
          backgroundColor: AppColors.scaffoldClr,
          backgroundImage: AssetImage('assets/images/personal-profile.png'),
        ),
        SizedBox(height: 20),
        Text(user?.displayName ?? "User", style: AppStyles.style24Bold),
        SizedBox(height: 8),
        Text(
          user?.email ?? "No email",
          style: TextStyle(color: AppColors.textSecondaryClr, fontSize: 16),
        ),
      ],
    );
  }
}