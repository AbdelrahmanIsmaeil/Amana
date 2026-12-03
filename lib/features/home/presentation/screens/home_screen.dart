import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/core/widgets/search_text_field.dart';
import 'package:amana/features/home/presentation/widgets/categories_section.dart';
import 'package:amana/features/home/presentation/widgets/circle_button.dart';
import 'package:amana/features/home/presentation/widgets/item_card.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key,required this.onLostTap,required this.onFoundTap});

  final onLostTap;
  final onFoundTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                SizedBox(height: 16,),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Good morning, Ahmed", style: AppStyles.style24Bold),
                          Text("A little kindness goes a long way", style: AppStyles.style12Medium.copyWith(color: AppColors.textSecondaryClr)),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.scaffoldClr,
                      backgroundImage: AssetImage("assets/images/personal-profile.png"),
                    )
                  ],
                ),
                SizedBox(height: 28,),
                SearchTextField(hintText: "What are you looking for?",),
                SizedBox(height: 18,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleButton(
                      assetName: "assets/icons/search.svg",
                      title: "Lost",
                      subtitle: "Something?",
                      textColor: Color(0xFF1A1545),
                      iconColor: Colors.black,
                      color: AppColors.infoClr,
                      onTap: onLostTap,
                    ),
                    SizedBox(width: 15),
                    CircleButton(
                      assetName: "assets/icons/back-hand.svg",
                      title: "Found",
                      subtitle: " Something?",
                      textColor: Colors.white,
                      iconColor: Colors.white,
                      color: AppColors.primaryClr,
                      onTap: onFoundTap,
                    ),
                  ],
                ),
                SizedBox(height: 23),
                Text("Every item has a way home",
                  style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)
                ),
                SizedBox(height: 8),
                CategoriesSection(),
                ItemCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}