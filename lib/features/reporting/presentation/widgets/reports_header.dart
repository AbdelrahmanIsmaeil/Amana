import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/core/themes/app_colors.dart';
import 'package:flutter/material.dart';

class ReportsHeader extends StatelessWidget {
  const ReportsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Your Amana",
          style: AppStyles.style33ExtraBold
        ),
        SizedBox(height: 4),
        Text(
          "Every report is a chance to reconnect",
          style: AppStyles.style14Regular.copyWith(color: AppColors.skipClr),
        ),
      ],
    );
  }
}