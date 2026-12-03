import 'package:amana/features/profile/presentation/widgets/logout_button.dart';
import 'package:amana/features/profile/presentation/widgets/profile_header.dart';
import 'package:amana/features/profile/presentation/widgets/profile_info.dart';
import 'package:amana/features/profile/presentation/widgets/profile_menu.dart';
import 'package:amana/features/profile/presentation/widgets/profile_stats.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onReportsTap});
  final void Function()? onReportsTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileHeader(),
                SizedBox(height: 15),
                Center(child: ProfileInfo()),
                SizedBox(height: 25),
                ProfileStats(),
                SizedBox(height: 10),
                ProfileMenu(onReportsTap: onReportsTap),
                SizedBox(height: 30),
                LogoutButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}