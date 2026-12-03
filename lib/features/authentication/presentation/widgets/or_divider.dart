import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.primaryClr, height: 2,)),
        Text(
          '   Or Continue With   ',
          style: AppStyles.style14Regular.copyWith(color: AppColors.skipClr),
        ),
        Expanded(child: Divider(color: AppColors.primaryClr, height: 2,)),
      ],
    );
  }
}