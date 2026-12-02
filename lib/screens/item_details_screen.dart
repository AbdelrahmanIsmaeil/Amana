import 'package:flutter/material.dart';

class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryPurple = Color(0xFF6C5CE7);
    const Color softPurpleBg = Color(0xFFEDE9FE);
    const Color borderPurple = Color(0xFFD8D0FA);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: primaryPurple,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.chevron_left,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
        centerTitle: true,
        title: const Text(
          'Item details',
          style: TextStyle(
            color: Color(0xFF14142B),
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
                  color: Color(0xFF4E4B66),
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
              child: Container(
                height: 230,
                width: double.infinity,
                color: const Color(0xFFF3F4F6),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 72,
                  color: Color(0xFF8B5E3C),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Brown leather wallet',
              style: TextStyle(
                color: Color(0xFF14142B),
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
                    color: primaryPurple,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Found',
                    style: TextStyle(
                      color: Colors.white,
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
                    color: softPurpleBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 7, color: primaryPurple),
                      SizedBox(width: 5),
                      Text(
                        'Open',
                        style: TextStyle(
                          color: primaryPurple,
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
                    color: Color(0xFF6E7191),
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
                color: Color(0xFF4E4B66),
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
                  color: Color(0xFF4E4B66),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'king salman international university, El tur',
                    style: TextStyle(
                      color: Color(0xFF2B2B3D),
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
                  color: Color(0xFF4E4B66),
                ),
                SizedBox(width: 8),
                Text(
                  '12 Feb 2026 · 9:45 AM',
                  style: TextStyle(
                    color: Color(0xFF2B2B3D),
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
                color: softPurpleBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderPurple),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on, color: Color(0xFF3F3D56), size: 28),
                  SizedBox(height: 6),
                  Text(
                    'Approximate location',
                    style: TextStyle(
                      color: Color(0xFF4E4B66),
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
                  color: Color(0xFF4E4B66),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ownership is verified before handover.',
                    style: TextStyle(color: Color(0xFF6E7191), fontSize: 13),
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
                  backgroundColor: const Color(0xFF7C6CF0),
                  foregroundColor: Colors.white,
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
