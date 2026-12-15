
import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ItemDescription extends StatelessWidget {
  const ItemDescription({super.key, required this.item});
    final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Found near the reading lounge. Kept safe while it finds its way back to its owner',
      style: AppStyles.style16Bold.copyWith(color:AppColors.skipClr ,height: 1.5,)
    );
  }
}