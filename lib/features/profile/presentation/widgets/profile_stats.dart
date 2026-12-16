import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/features/authentication/data/services/firestore_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class ProfileStats extends StatefulWidget {
  const ProfileStats({super.key});

  @override
  State<ProfileStats> createState() => _ProfileStatsState();
}

class _ProfileStatsState extends State<ProfileStats> {
  bool isLoading = true;
  String? error;
  int reportsCount = 0;
  int reunionsCount = 0;
  int claimsCount = 0;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  Future<void> loadStats() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final service = FirestoreService();
      final reportsFuture = service.getMyItems();
      final claimsFuture = service.getMyClaims();
      final reports = await reportsFuture;
      final claims = await claimsFuture;
      if (!mounted) return;

      setState(() {
        reportsCount = reports.length;
        claimsCount = claims.length;
        reunionsCount = claims
            .where((claim) => claim["status"] == "approved")
            .length;
        isLoading = false;
      });
    } on FirebaseException catch (exception) {
      if (!mounted) return;
      setState(() {
        error = exception.message ?? "Could not load profile stats.";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.whiteClr,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.primaryClr),
      ),
      child: isLoading
          ? Center(
              child: CircularProgressIndicator(color: AppColors.primaryClr),
            )
          : error != null
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Text(error!, textAlign: TextAlign.center),
                  TextButton(onPressed: loadStats, child: Text("Try again")),
                ],
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatValue(value: reportsCount, label: "Reports"),
                _StatValue(value: reunionsCount, label: "Reunions"),
                _StatValue(value: claimsCount, label: "Claims"),
              ],
            ),
    );
  }
}

class _StatValue extends StatelessWidget {
  const _StatValue({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: AppStyles.style24Bold.copyWith(color: AppColors.primaryClr),
        ),
        Text(
          label,
          style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr),
        ),
      ],
    );
  }
}
