import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ProfileStats extends StatelessWidget {
  const ProfileStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.whiteClr,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.primaryClr)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              Text('12', style: AppStyles.style24Bold.copyWith(color: AppColors.primaryClr)),
              Text('Reports', style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
            ],
          ),
          Column(
            children: [
              Text('8', style: AppStyles.style24Bold.copyWith(color: AppColors.primaryClr)),
              Text('Reunions', style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
            ],
          ),
          Column(
            children: [
              Text('5', style: AppStyles.style24Bold.copyWith(color: AppColors.primaryClr)),
              Text('Claims', style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
            ],
          ),
        ],
      ),
    );
  }
}