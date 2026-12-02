import 'package:amana/core/themes/app_colors.dart';
import 'package:flutter/material.dart';

class YourAmanaScreen extends StatefulWidget {
  const YourAmanaScreen({super.key});

  @override
  State<YourAmanaScreen> createState() => _YourAmanaScreenState();
}

class _YourAmanaScreenState extends State<YourAmanaScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldClr,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldClr,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Your Amana',
          style: TextStyle(
            color: AppColors.textPrimaryClr,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.primaryLightClr,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTabButton(index: 0, label: 'Active (2)'),
                  ),
                  Expanded(
                    child: _buildTabButton(index: 1, label: 'Returned (4)'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: _selectedTab == 0
                    ? [
                        _buildAmanaCard(
                          title: 'Brown leather wallet',
                          status: 'Open',
                          dateText: '12 Feb 2026',
                          locationText: 'Reading lounge',
                          imagePath:
                              'assets/images/Leather-wallet-photograph.png',
                          isActive: true,
                        ),
                        const SizedBox(height: 12),
                        _buildAmanaCard(
                          title: 'Student ID & keys',
                          status: 'Pending',
                          dateText: '10 Feb 2026',
                          locationText: 'Main library',
                          imagePath:
                              'assets/images/Leather-wallet-photograph.png',
                          isActive: true,
                        ),
                      ]
                    : [
                        _buildAmanaCard(
                          title: 'Blue backpack',
                          status: 'Returned',
                          dateText: '02 Feb 2026',
                          locationText: 'Student center',
                          imagePath:
                              'assets/images/Leather-wallet-photograph.png',
                          isActive: false,
                        ),
                      ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton({required int index, required String label}) {
    final bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryClr : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.whiteClr : AppColors.textPrimaryClr,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildAmanaCard({
    required String title,
    required String status,
    required String dateText,
    required String locationText,
    required String imagePath,
    required bool isActive,
  }) {
    final Color badgeBg = isActive
        ? AppColors.primaryLightClr
        : AppColors.successClr.withValues(alpha: 0.15);
    final Color badgeFg = isActive
        ? AppColors.primaryClr
        : AppColors.successClr;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceClr,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderClr),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 64,
              height: 64,
              child: Image.asset(imagePath, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.textPrimaryClr,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: badgeFg,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '$locationText · $dateText',
                  style: const TextStyle(
                    color: AppColors.textSecondaryClr,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
