import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key,});


  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Profile', style: AppStyles.style24Bold),
        IconButton(
          onPressed: (){},
          icon: Icon(Icons.edit_outlined, size: 30),
        ),
      ],
    );
  }
}