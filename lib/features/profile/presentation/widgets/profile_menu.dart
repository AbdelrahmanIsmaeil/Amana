import 'package:amana/core/themes/app_colors.dart';
import 'package:flutter/material.dart';

import 'profile_menu_item.dart';

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({
    super.key,
    this.onReportsTap,
    this.onClaimsTap,
  });

  final void Function()? onReportsTap;
  final void Function()? onClaimsTap;


  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteClr,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: AppColors.primaryClr),
      ),
      child: Column(
        children: [
          ProfileMenuItem(
            iconPath: 'assets/icons/reports.svg',
            title: 'My Reports',
            onTap: onReportsTap,
          ),
          ProfileMenuItem(
            iconPath: 'assets/icons/found.svg',
            title: 'My Claims',
            onTap: onClaimsTap,
          ),
          ProfileMenuItem(
            iconPath: 'assets/icons/profile.svg',
            title: 'Account Settings',
            onTap: null,
          ),
          ProfileMenuItem(
            iconPath: 'assets/icons/trust_shield.svg',
            title: 'Privacy',
            onTap: null,
          ),
          ProfileMenuItem(
            iconPath: 'assets/icons/help.svg',
            title: 'Help & Support',
            onTap: null,
          ),
        ],
      ),
    );
  }
}
