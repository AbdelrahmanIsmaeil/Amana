import 'package:amana/core/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_segment/flutter_advanced_segment.dart';

class LostFoundToggle extends StatefulWidget {
  const LostFoundToggle({
    super.key,
    this.onChanged,
    required this.first,
    required this.second,
    this.initialValue = 'lost',
  });

  final void Function(String)? onChanged;
  final String first;
  final String second;
  final String initialValue;

  @override
  State<LostFoundToggle> createState() => _LostFoundToggleState();
}

class _LostFoundToggleState extends State<LostFoundToggle> {
  late final ValueNotifier<String> controller;

  @override
  void initState() {
    super.initState();
    controller = ValueNotifier<String>(widget.initialValue);
    controller.addListener(() => widget.onChanged?.call(controller.value));
  }

  @override
  void didUpdateWidget(covariant LostFoundToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      controller.value = widget.initialValue;
    }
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
      segments: {'lost': widget.first, 'found': widget.second},
      sliderOffset: 0,
      itemPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      activeStyle: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ),
      inactiveStyle: TextStyle(
        color: Colors.grey,
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteClr,
        borderRadius: BorderRadius.circular(50),
      ),
      sliderDecoration: BoxDecoration(
        color: AppColors.primaryClr,
        borderRadius: BorderRadius.circular(50),
      ),
    );
  }
}
