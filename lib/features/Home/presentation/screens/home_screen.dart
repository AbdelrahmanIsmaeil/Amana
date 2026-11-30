import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/features/found/presentation/screens/found_item_screen.dart';
import 'package:amana/features/home/presentation/widgets/categories_section.dart';
import 'package:amana/features/home/presentation/widgets/circle_button.dart';
import 'package:amana/features/home/presentation/widgets/item_card.dart';
import 'package:amana/features/lost/presentation/screens/lost_item_screen.dart';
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
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Good morning, Ahmed", style: AppStyles.style24Bold),
                        Text("A little kindness goes a long way", style: AppStyles.style12Medium.copyWith(color: AppColors.textSecondaryClr)),
                      ],
                    ),
                    Spacer(),
                    Expanded(
                      child: CircleAvatar(
                        radius: 32,
                        backgroundImage: AssetImage("assets/images/personal-profile.png"),
                      ),
                    )
                  ],
                ),
                SizedBox(height: 28,),
                TextField(
                  cursorColor: AppColors.primaryClr,
                  cursorWidth: 2.5,
                  decoration: InputDecoration(
                    fillColor: AppColors.whiteClr,
                    filled: true,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(left: 15),
                      child: Icon(Icons.search, color: AppColors.skipClr, fontWeight: FontWeight.w900,),
                    ),
                    hintText: "What are you looking for?",
                    hintStyle: AppStyles.style14Regular.copyWith(color: AppColors.textSecondaryClr),
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: CircleAvatar(backgroundColor: AppColors.primaryClr, 
                      child: IconButton(onPressed: (){}, 
                      icon: Icon(Icons.tune, color: AppColors.scaffoldClr, fontWeight: FontWeight.w900,))),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: AppColors.borderClr,
                        width: 2
                      )
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: AppColors.primaryClr,
                        width: 2.5
                      )
                    ),
                  ),
                ),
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