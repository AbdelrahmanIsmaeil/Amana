import 'package:amana/core/themes/app_colors.dart';
import 'package:flutter/material.dart';

class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldClr,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldClr,
        elevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primaryClr,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.chevron_left,
                color: AppColors.whiteClr,
                size: 24,
              ),
            ),
          ),
        ),
        centerTitle: true,
        title: const Text(
          'Item details',
          style: TextStyle(
            color: AppColors.textPrimaryClr,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Owner view',
                style: TextStyle(
                  color: AppColors.skipClr,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: double.infinity,
                height: 225,
                child: Image.asset(
                  'assets/images/Leather-wallet-photograph.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Brown leather wallet',
              style: TextStyle(
                color: AppColors.textPrimaryClr,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryClr,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Found',
                    style: TextStyle(
                      color: AppColors.whiteClr,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLightClr,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 7, color: AppColors.primaryClr),
                      SizedBox(width: 5),
                      Text(
                        'Open',
                        style: TextStyle(
                          color: AppColors.primaryClr,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Report #AM-2048',
                  style: TextStyle(
                    color: AppColors.textSecondaryClr,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Found near the reading lounge. Kept safe while it finds its way back to its owner.',
              style: TextStyle(
                color: AppColors.skipClr,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            const Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.skipClr,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'king salman international university, El tur',
                    style: TextStyle(
                      color: AppColors.textPrimaryClr,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 17,
                  color: AppColors.skipClr,
                ),
                SizedBox(width: 8),
                Text(
                  '12 Feb 2026 · 9:45 AM',
                  style: TextStyle(
                    color: AppColors.textPrimaryClr,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              height: 125,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primaryLightClr,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderClr),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_on,
                    color: AppColors.textPrimaryClr,
                    size: 28,
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Approximate location',
                    style: TextStyle(
                      color: AppColors.skipClr,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: AppColors.skipClr,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ownership is verified before handover.',
                    style: TextStyle(
                      color: AppColors.textSecondaryClr,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryClr,
                  foregroundColor: AppColors.whiteClr,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                onPressed: () {},
                child: const Text(
                  'This might be mine',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
