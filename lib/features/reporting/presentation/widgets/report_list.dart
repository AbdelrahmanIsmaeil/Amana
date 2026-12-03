import 'package:amana/core/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'report_card.dart';

class ReportList extends StatelessWidget {
  const ReportList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ReportCard(
          imagePath: 'assets/images/Leather-wallet-photograph.png',
          title: 'Brown Leather Wallet',
          status: 'Open',
          statusColor: AppColors.surfaceClr,
          type: 'Found',
          location: 'El-Tur',
          footerText: '2 claims to review',
          footerColor: AppColors.surfaceClr,
        ),
        SizedBox(height: 20),
        ReportCard(
          imagePath: 'assets/images/Leather-wallet-photograph.png',
          title: 'iPhone 14 Pro',
          status: 'Pending',
          statusColor: AppColors.successLightClr,
          type: 'Lost',
          location: 'El-Tur',
          footerText: 'No claims yet · Edit report',
          footerColor: AppColors.surfaceClr,
        ),
      ],
    );
  }
}