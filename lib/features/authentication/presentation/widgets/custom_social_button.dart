import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class CustomSocialButton
    extends
        StatelessWidget {
  const CustomSocialButton({
    super.key,
    required this.text,
    required this.iconPath,
    this.onPressed,
  });

  final String text;
  final String iconPath;
  final VoidCallback? onPressed;

  @override
  Widget build(
    BuildContext context,
  ) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.fromLTRB(20, 15, 20, 15),
        side: BorderSide(color: AppColors.borderSocialClr, width: 0.5),
        backgroundColor: AppColors.lightBlueClr,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            26,
          ),
        ),
      ),
      onPressed: onPressed,
      icon: SizedBox(
        width: 25,
        height: 25,
        child: Image.asset(
        iconPath,
          width: 25,
          height: 25,
        ),
      ),
      label: Text(
        text,
        style: AppStyles.style16ExtraBold.copyWith(
          color: AppColors.blackClr,
        ),
      ),
    );
  }
}
