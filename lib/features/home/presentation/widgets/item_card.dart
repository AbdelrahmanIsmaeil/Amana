import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/features/home/presentation/screens/item_details_screen.dart';
import 'package:flutter/material.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text("Recently nearby", style: AppStyles.style18ExtraBold),
            Spacer(),
            TextButton(
              onPressed: () {},
              child: Text("See all", style: AppStyles.style14Bold.copyWith(color: AppColors.primaryClr)),
            ),
          ],
        ),
        ListView.separated(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        separatorBuilder: (context, index) => SizedBox(height: 8,),
        itemCount: 10,
        itemBuilder: ((context, index) {
          return GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => ItemDetailsScreen()));
            },
            child: Card(
            color: AppColors.whiteClr,
            shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: AppColors.primaryClr, width: 1.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Row(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    child: Image(image: AssetImage("assets/images/Leather-wallet-photograph.png")),
                  ),
                  SizedBox(width: 14,),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryClr,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      width: 61,
                      height: 24,
                      child: Center(child: Text("Found", style: AppStyles.style11Bold.copyWith(color: AppColors.whiteClr),)),
                      ),
                      SizedBox(height: 4,),
                      Text("Leather wallet", style: AppStyles.style16Bold,),
                      Text("Library", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
                      Text("2h ago", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
                    ],
                  ),
                ],
              ),
            )
            ),
          );
        }), 
        ),
      ],
    );
  }
}