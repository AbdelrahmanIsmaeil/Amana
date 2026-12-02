import 'package:amana/core/themes/app_colors.dart';
import 'package:flutter/material.dart';

class CustomIndicator extends StatelessWidget {
  const CustomIndicator({super.key, required this.active});
  final bool active;
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(duration: Duration(milliseconds: 250),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(100),
      color: active ? AppColors.primaryClr : AppColors.indicatorClr
    ),
    width: active ? 30: 10,
    height: 10,
    );
  }
}