import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ItemLocationInfo extends StatelessWidget {
  const ItemLocationInfo({super.key, required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final location = item["location"]?.toString().trim();
    final rawDate = item["date"];
    final date = rawDate is Timestamp
        ? rawDate.toDate()
        : rawDate is DateTime
        ? rawDate
        : rawDate is String
        ? DateTime.tryParse(rawDate)
        : null;

    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.location_on_outlined, size: 25),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                location?.isNotEmpty == true
                    ? location!
                    : "Location not provided",
                style: AppStyles.style13Bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.calendar_month_outlined, size: 25),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                date == null
                    ? "Date not provided"
                    : MaterialLocalizations.of(context)
                          .formatMediumDate(date.toLocal()),
                style: AppStyles.style13Bold.copyWith(color: AppColors.skipClr),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
