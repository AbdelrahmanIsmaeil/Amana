import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:flutter/material.dart";
import "package:flutter_svg/flutter_svg.dart";

class NoSearchResults extends StatelessWidget {
  const NoSearchResults({super.key, required this.onClear, required this.imagePath});

  final void Function()? onClear;
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 150,),
          SvgPicture.asset(imagePath, width: 110, height: 110),
          SizedBox(height: 24),
          Text("No items found", style: AppStyles.style18SemiBold.copyWith(color: AppColors.titleContainerClr)),
          SizedBox(height: 8),
          Text("Try a different word or category", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
          SizedBox(height: 20),
          OutlinedButton(
            onPressed: onClear,
            style: OutlinedButton.styleFrom(
              minimumSize: Size(160, 48),
              side: BorderSide(color: AppColors.primaryClr),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: Text("Clear search", style: AppStyles.style14SemiBold.copyWith(color: AppColors.primaryClr)),
          ),
        ],
      ),
    );
  }
}