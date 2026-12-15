
import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ItemLocationInfo extends StatelessWidget {
  const ItemLocationInfo({super.key, required this.item});
    final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 25,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'King Salman International University, El Tur',
                style: AppStyles.style13Bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 25,
            ),
            SizedBox(width: 12),
            Text(
              '12 Feb 2026 · 9:45 AM',
              style: AppStyles.style13Bold.copyWith(color: AppColors.skipClr)
            ),
          ],
        ),
      ],
    );
  }
}