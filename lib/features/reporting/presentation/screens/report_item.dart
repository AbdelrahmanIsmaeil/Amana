import 'dart:developer';
import 'dart:io';

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/features/reporting/presentation/widgets/lost_found_toggle.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:amana/features/reporting/presentation/widgets/report_image_picker.dart';
import 'package:amana/features/reporting/presentation/widgets/report_date_field.dart';
import 'package:amana/features/reporting/presentation/widgets/report_text_field.dart';
import 'package:amana/features/reporting/presentation/widgets/report_submit_button.dart';

class ReportItem extends StatefulWidget {
  const ReportItem({super.key});

  @override
  State<ReportItem> createState() => _ReportItemState();
}

class _ReportItemState extends State<ReportItem> {
  DateTime? selectedDate;
  Future<void> pickDate() async {
    final date = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030),);
    if (date != null) {
      setState(() { selectedDate = date; });
    }
  }
  XFile? selectedImage;
  Future<void> pickImage() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.camera,);
      if (image != null) {
        log('Image path: ${image.path}');
        log('Image exists: ${await File(image.path).exists()}');
        setState(() { selectedImage = image; });
      }
    } catch (e) {
      log('camera error: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
  return Scaffold(
  appBar: AppBar(
    leading: Padding(
      padding: EdgeInsets.fromLTRB(23, 8, 0, 12),
      child: Container(
        decoration: BoxDecoration(color: AppColors.primaryClr, borderRadius: BorderRadius.circular(8),),
        child: IconButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18, fontWeight: FontWeight.w900,),
        ),
      ),
    ),
    title: Text("Report an item", style: AppStyles.style28ExtraBold,),
    centerTitle: true,
  ),
  body: SafeArea(
    child: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  LostFoundToggle(first: 'I Lost Something', second: 'I Found Something',),
                  SizedBox(height: 20),
                  ReportImagePicker(
                    selectedImage: selectedImage == null ? null : File(selectedImage!.path),
                    onTap: pickImage,
                  ),
                  SizedBox(height: 28),
                  Text("Item title", style: AppStyles.style12Medium,),
                  SizedBox(height: 8),
                  ReportTextField(hintText: "Navy canvas backpack"),
                  SizedBox(height: 12),
                  Text("Category", style: AppStyles.style12Medium,),
                  SizedBox(height: 8),
                  ReportTextField(hintText: "Bags & accessories"),
                  SizedBox(height: 12),
                  Text("Description", style: AppStyles.style12Medium,),
                  SizedBox(height: 8),
                  ReportTextField(
                    hintText: "Describe your item...",
                    maxLines: 4,
                    maxLength: 500,
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Last seen", style: AppStyles.style12Medium,),
                            SizedBox(height: 8),
                            ReportTextField(hintText: "Library"),
                          ],
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                      child: ReportDateField(
                        selectedDate: selectedDate,
                        onTap: pickDate,
                      ),
                    ),
                    ],
                  ),
                  SizedBox(height: 18),
                  Center(child: Text("Keep private details out of your public report",),),
                  SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: ReportSubmitButton(),
            ),
          ],
        ),
      ),
    );
  }
}