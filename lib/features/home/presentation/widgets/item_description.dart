import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ItemDescription extends StatelessWidget {
  const ItemDescription({super.key, required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    return Text(
      item["description"]?.toString().trim().isNotEmpty == true
          ? item["description"].toString()
          : "No description provided.",
      style: AppStyles.style16Bold.copyWith(
        color: AppColors.skipClr,
        height: 1.5,
      ),
    );
  }
}
