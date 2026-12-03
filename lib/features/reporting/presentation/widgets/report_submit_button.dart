
import 'dart:developer';

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ReportSubmitButton extends StatelessWidget {
  const ReportSubmitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton(
        onPressed: () {
          log("submit button pressed");
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryClr,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
          ),
        ),
        child: Text(
          "Submit report",
          style: AppStyles.style16SemiBold.copyWith(
            color: AppColors.whiteClr,
          ),
        ),
      ),
    );
  }
}