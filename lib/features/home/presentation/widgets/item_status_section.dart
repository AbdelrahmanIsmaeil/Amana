import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ItemStatusSection extends StatelessWidget {
  const ItemStatusSection({super.key, required this.item});
    final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Brown leather wallet", style: AppStyles.style24Bold),
        SizedBox(height: 10),
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryClr,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Found', style: TextStyle(color: AppColors.whiteClr)),
            ),
            SizedBox(width: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceClr,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.circle, size: 7, color: AppColors.primaryClr),
                  SizedBox(width: 6),
                  Text('Open', style: TextStyle(color: AppColors.primaryClr)),
                ],
              ),
            ),
            Spacer(),
            Text(
              'Report #AM-2048',
              style: AppStyles.style12Medium.copyWith(
                color: AppColors.textSecondaryClr,
              ),
            ),
          ],
        ),
      ],
    );
  }
}