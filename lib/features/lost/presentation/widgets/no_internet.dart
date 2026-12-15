import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:flutter/material.dart";
import "package:flutter_svg/flutter_svg.dart";

class NoInternet extends StatelessWidget {
  const NoInternet({super.key, required this.onRetry, required this.imagePath});

  final void Function()? onRetry;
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
          Text("No internet connection", style: AppStyles.style18SemiBold.copyWith(color: AppColors.titleContainerClr)),
          SizedBox(height: 8),
          Text("Check your connection and try again.", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
          SizedBox(height: 20),
          SizedBox(
            width: 160,
            child: ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryClr,
                minimumSize: Size(double.infinity, 48),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: Text("Retry", style: AppStyles.style14SemiBold.copyWith(color: AppColors.whiteClr)),
            ),
          ),
        ],
      ),
    );
  }
}