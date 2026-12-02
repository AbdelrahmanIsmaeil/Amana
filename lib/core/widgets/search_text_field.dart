import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class SearchTextField extends StatelessWidget {
  const SearchTextField({super.key, required this.hintText});
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      cursorColor: AppColors.primaryClr,
      cursorWidth: 2.5,
      decoration: InputDecoration(
        fillColor: AppColors.whiteClr,
        filled: true,
        prefixIcon: Padding(
          padding: EdgeInsets.only(left: 15),
          child: Icon(Icons.search, color: AppColors.skipClr, fontWeight: FontWeight.w900,),
        ),
        hintText: hintText,
        hintStyle: AppStyles.style14Regular.copyWith(color: AppColors.textSecondaryClr),
        suffixIcon: Padding(
          padding: EdgeInsets.only(right: 8),
          child: CircleAvatar(backgroundColor: AppColors.primaryClr, 
          child: IconButton(onPressed: (){}, 
          icon: Icon(Icons.tune, color: AppColors.scaffoldClr, fontWeight: FontWeight.w900,))),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(
            color: AppColors.borderClr,
            width: 2
          )
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(
            color: AppColors.primaryClr,
            width: 2.5
          )
        ),
      ),
    );
  }
}