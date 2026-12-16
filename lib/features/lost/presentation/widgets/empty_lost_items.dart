import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/features/onboarding/presentation/widgets/custom_elevated_button.dart";
import "package:flutter/material.dart";
import "package:flutter_svg/flutter_svg.dart";

class EmptyLostItems extends StatelessWidget {
  const EmptyLostItems({
    super.key,
    required this.onReport,
    required this.imagePath,
    this.itemType = "lost",
  });

  final void Function()? onReport;
  final String imagePath;
  final String itemType;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 150),
          SvgPicture.asset(imagePath, width: 110, height: 110),
          SizedBox(height: 24),
          Text(
            "No $itemType items yet",
            style: AppStyles.style18SemiBold.copyWith(
              color: AppColors.titleContainerClr,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Your reports will appear here.",
            style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr),
          ),
          SizedBox(height: 20),
          SizedBox(
            width: 160,
            child: CustomElevatedButton(
              text: "Report an item",
              onPressed: onReport,
            ),
          ),
        ],
      ),
    );
  }
}
