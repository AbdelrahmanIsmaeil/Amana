import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class ReportDateField extends StatelessWidget {
  const ReportDateField({
    super.key,
    required this.selectedDate,
    required this.onTap,
  });

  final DateTime? selectedDate;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final dateText = selectedDate == null
        ? "Select date"
        : "${selectedDate!.day} ${_monthName(selectedDate!.month)} ${selectedDate!.year}";
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Date", style: AppStyles.style12Medium),
        SizedBox(height: 8),
        TextField(
          readOnly: true,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: dateText,
            suffixIcon: Icon(Icons.calendar_month, color: AppColors.primaryClr),
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.indicatorClr),
              borderRadius: BorderRadius.circular(20),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.primaryDarkClr, width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }

  String _monthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month - 1];
  }
}
