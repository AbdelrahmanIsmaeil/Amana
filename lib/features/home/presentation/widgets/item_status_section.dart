import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ItemStatusSection extends StatelessWidget {
  const ItemStatusSection({super.key, required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final title = item["title"]?.toString().trim();
    final type = item["type"]?.toString().toLowerCase();
    final category = item["category"]?.toString().trim();
    final status = item["status"]?.toString().trim();
    final id = item["id"]?.toString().trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title?.isNotEmpty == true ? title! : "Untitled item",
          style: AppStyles.style24Bold,
        ),
        SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: type == "lost"
                    ? AppColors.infoClr
                    : AppColors.primaryClr,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                type == "lost" ? "Lost" : "Found",
                style: TextStyle(color: AppColors.whiteClr),
              ),
            ),
            if (category?.isNotEmpty == true)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceClr,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category!,
                  style: TextStyle(color: AppColors.primaryClr),
                ),
              ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceClr,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status?.isNotEmpty == true ? status! : "Open",
                style: TextStyle(color: AppColors.primaryClr),
              ),
            ),
          ],
        ),
        if (id?.isNotEmpty == true) ...[
          SizedBox(height: 8),
          Text(
            "Report #$id",
            style: AppStyles.style12Medium.copyWith(
              color: AppColors.textSecondaryClr,
            ),
          ),
        ],
      ],
    );
  }
}
