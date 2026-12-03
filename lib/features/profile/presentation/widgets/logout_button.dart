import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class LogoutButton
    extends
        StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(
    BuildContext context,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.whiteClr,
          foregroundColor: AppColors.errorClr,
          side: BorderSide(
            color: AppColors.errorClr,
            width: 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              16,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(
              Icons.logout,
              size: 25,
            ),
            SizedBox(
              width: 10,
            ),
            Text(
              'Log Out',
              style: AppStyles.style16ExtraBold,
            ),
          ],
        ),
      ),
    );
  }
}
