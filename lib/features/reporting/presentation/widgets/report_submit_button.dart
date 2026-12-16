import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ReportSubmitButton extends StatelessWidget {
  const ReportSubmitButton({
    super.key,
    this.onPressed,
    required this.isLoading,
    this.label = "Submit report",
  });

  final void Function()? onPressed;
  final bool isLoading;
  final String label;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryClr,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
          ),
        ),
        child: isLoading
            ? CircularProgressIndicator(color: AppColors.whiteClr)
            : Text(
                label,
                style: AppStyles.style16SemiBold.copyWith(
                  color: AppColors.whiteClr,
                ),
              ),
      ),
    );
  }
}
