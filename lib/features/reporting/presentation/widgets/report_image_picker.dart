import 'dart:io';

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

class ReportImagePicker extends StatelessWidget {
  const ReportImagePicker({
    super.key,
    required this.selectedImage,
    required this.onTap,
    this.currentImageUrl,
  });

  final File? selectedImage;
  final void Function()? onTap;
  final String? currentImageUrl;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          color: AppColors.primaryClr,
          strokeWidth: 2,
          dashPattern: [6, 5],
          radius: Radius.circular(22),
          padding: EdgeInsets.zero,
        ),
        child: Container(
          height: 104,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surfaceClr,
            borderRadius: BorderRadius.circular(22),
          ),
          child: selectedImage == null && (currentImageUrl?.isEmpty ?? true)
              ? Row(
                  children: [
                    SizedBox(width: 24),
                    Icon(Icons.camera_alt_outlined),
                    SizedBox(width: 18),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Add a photo",
                          style: AppStyles.style16ExtraBold.copyWith(
                            color: AppColors.primaryClr,
                          ),
                        ),
                        Text(
                          "Optional · A clear photo helps",
                          style: AppStyles.style13Regular.copyWith(
                            color: AppColors.skipClr,
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: selectedImage != null
                            ? Image.file(
                                selectedImage!,
                                width: 68,
                                height: 68,
                                fit: BoxFit.cover,
                              )
                            : Image.network(
                                currentImageUrl!,
                                width: 68,
                                height: 68,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      width: 68,
                                      height: 68,
                                      color: AppColors.indicatorClr,
                                      child: Icon(Icons.image_not_supported),
                                    ),
                              ),
                      ),
                      SizedBox(width: 14),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Change photo",
                            style: AppStyles.style16ExtraBold.copyWith(
                              color: AppColors.primaryClr,
                            ),
                          ),
                          Text(
                            selectedImage == null
                                ? "Current photo"
                                : "New photo selected",
                            style: AppStyles.style13Regular.copyWith(
                              color: AppColors.skipClr,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
