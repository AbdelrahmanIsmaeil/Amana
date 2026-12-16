import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ItemMapSection extends StatelessWidget {
  const ItemMapSection({super.key, required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 122,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceClr,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 30,
              color: AppColors.skipClr,
            ),
            SizedBox(height: 12),
            Text(
              item["location"]?.toString().trim().isNotEmpty == true
                  ? item["location"].toString()
                  : 'Location not provided',
              style: AppStyles.style14Regular.copyWith(
                color: AppColors.skipClr,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
