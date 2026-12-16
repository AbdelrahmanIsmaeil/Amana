import 'package:amana/features/profile/presentation/widgets/logout_button.dart';
import 'package:amana/features/profile/presentation/widgets/profile_header.dart';
import 'package:amana/features/profile/presentation/widgets/profile_info.dart';
import 'package:amana/features/profile/presentation/widgets/profile_menu.dart';
import 'package:amana/features/profile/presentation/widgets/profile_stats.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.onReportsTap,
    this.onClaimsTap,
  });

  final void Function()? onReportsTap;
  final void Function()? onClaimsTap;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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
                ProfileMenu(
                  onReportsTap: widget.onReportsTap,
                  onClaimsTap: widget.onClaimsTap,
                ),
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
