
import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/features/home/presentation/widgets/claim_button.dart';
import 'package:amana/features/home/presentation/widgets/item_description.dart';
import 'package:amana/features/home/presentation/widgets/item_image.dart';
import 'package:amana/features/home/presentation/widgets/item_location_info.dart';
import 'package:amana/features/home/presentation/widgets/item_map_section.dart';
import 'package:amana/features/home/presentation/widgets/item_status_section.dart';
import 'package:amana/features/home/presentation/widgets/ownership_note.dart';
import 'package:flutter/material.dart';


class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
      padding: EdgeInsets.fromLTRB(23, 8, 0, 12),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primaryClr,
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios_new, color: Colors.white, size: 18, fontWeight: FontWeight.w900, ),
            ),
          ),
        ),
        title: Text(
          'Item details',
          style: AppStyles.style24ExtraBold
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Text(
            'Owner view',
            style: AppStyles.style13Bold.copyWith(color: AppColors.primaryClr)
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ItemImage(),
                SizedBox(height: 24),
                ItemStatusSection(),
                SizedBox(height: 28),
                ItemDescription(),
                SizedBox(height: 24),
                ItemLocationInfo(),
                SizedBox(height: 24),
                ItemMapSection(),
                SizedBox(height: 20),
                OwnershipNote(),
                SizedBox(height: 20),
                ClaimButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}