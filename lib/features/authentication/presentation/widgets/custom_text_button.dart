import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class CustomTextButton extends StatelessWidget {
  const CustomTextButton({
    super.key,
    required this.text,
    this.textClr,
    required this.onPressed,
  });
  final String text;
  final Color? textClr;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      onPressed: onPressed,
      child: Text(
        text,
        style: AppStyles.style16SemiBold.copyWith(
          color: textClr ?? AppColors.titleContainerClr,
          fontFamily: "Manrope",
        ),
      ),
    );
  }
}