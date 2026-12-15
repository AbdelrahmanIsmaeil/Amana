import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/features/authentication/presentation/screens/login_screen.dart';
import 'package:amana/features/authentication/data/services/firebase_auth_service.dart';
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
        onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => Dialog(
            backgroundColor: AppColors.whiteClr,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
            child: Padding(
              padding: EdgeInsets.all(26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Log Out?", style: AppStyles.style28ExtraBold.copyWith(color: AppColors.titleContainerClr)),
                  SizedBox(height: 16),
                  Text(
                    "Are you sure you want to log out of your account?",
                    style: AppStyles.style18SemiBold.copyWith(color: AppColors.skipClr, fontWeight: FontWeight.w400),
                  ),
                  SizedBox(height: 35),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryClr,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      child: Text("Log Out", style: TextStyle(color: Colors.white, fontSize: 18)),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: Text("Cancel", style: TextStyle(color: AppColors.skipClr, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        if (confirm != true) return;

        try {
          await FirebaseAuthService().logout();
          if (!context.mounted) return;
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginScreen()), (route) => false);
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Logout failed. Please try again.")),
          );
        }
      },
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
