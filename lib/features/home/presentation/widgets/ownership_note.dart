
import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class OwnershipNote extends StatelessWidget {
  const OwnershipNote({super.key, required this.item});
    final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.verified_user_outlined,
          size: 25,
          color: AppColors.skipClr
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            'Ownership is verified before handover',
            style: AppStyles.style14Bold.copyWith(color: AppColors.skipClr)
          ),
        ),
      ],
    );
  }
}