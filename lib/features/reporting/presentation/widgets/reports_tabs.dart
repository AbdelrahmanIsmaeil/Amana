import 'package:amana/core/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_segment/flutter_advanced_segment.dart';

class ReportsTabs extends StatefulWidget {
  const ReportsTabs({super.key, this.onChanged});

  final void Function(String)? onChanged;

  @override
  State<ReportsTabs> createState() => _ReportsTabsState();
}

class _ReportsTabsState extends State<ReportsTabs> {
  final controller = ValueNotifier<String>('reports');

  @override
  void initState() {
    super.initState();
    controller.addListener(() => widget.onChanged?.call(controller.value));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdvancedSegment(
      controller: controller,
      segments: {
        'reports': 'My reports',
        'claims': 'My claims',
      },
      sliderOffset: 0,
      itemPadding: EdgeInsets.symmetric(horizontal: 50, vertical: 16),
      activeStyle: TextStyle(color: Colors.white, fontSize: 18),
      inactiveStyle: TextStyle(
        color: AppColors.textSecondaryClr,
        fontSize: 18,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteClr,
        borderRadius: BorderRadius.circular(40),
      ),
      sliderDecoration: BoxDecoration(
        color: AppColors.primaryClr,
        borderRadius: BorderRadius.circular(40),
      ),
    );
  }
}