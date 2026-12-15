
import 'package:amana/core/themes/app_colors.dart';
import 'package:flutter/material.dart';

class ReportTextField extends StatelessWidget {
  const ReportTextField({
    super.key,
    required this.hintText,
    this.maxLines = 1,
    this.maxLength,
    this.controller,
  });

  final String hintText;
  final int maxLines;
  final int? maxLength;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.indicatorClr),
          borderRadius: BorderRadius.circular(20),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryDarkClr,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}