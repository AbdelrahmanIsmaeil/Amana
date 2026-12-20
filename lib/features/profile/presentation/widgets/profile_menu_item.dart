import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProfileMenuItem extends StatelessWidget {
  const ProfileMenuItem({
    super.key,
    required this.iconPath,
    required this.title, this.onTap,
  });

  final String iconPath;
  final String title;
  final void Function()? onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: SvgPicture.asset(iconPath,width: 24, height: 24,),
        title: Text(title, style: AppStyles.style14Medium),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondaryClr),
        onTap: onTap,
      ),
    );
  }
}