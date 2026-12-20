import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/features/home/presentation/screens/item_details_screen.dart';
import 'package:flutter/material.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({super.key, required this.items, this.onSeeAllTap});

  final List<Map<String, dynamic>> items;
  final VoidCallback? onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text("Recently nearby", style: AppStyles.style18ExtraBold),
            Spacer(),
            TextButton(
              onPressed: onSeeAllTap,
              child: Text("See all", style: AppStyles.style14Bold.copyWith(color: AppColors.primaryClr)),
            ),
          ],
        ),
        ListView.separated(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        separatorBuilder: (context, index) => SizedBox(height: 8,),
        itemCount: items.length,
        itemBuilder: ((context, index) {
          final imageUrl = items[index]["imageUrl"]?.toString() ?? "";
          return GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => ItemDetailsScreen(item: items[index],)));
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
                  ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        width: 80,
                        height: 80,
                        child: imageUrl.isEmpty
                            ? Image.asset(
                                "assets/images/wallet.webp",
                                fit: BoxFit.cover,
                              )
                            : Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(
                                    "assets/images/wallet.webp",
                                    fit: BoxFit.cover,
                                  );
                                },
                              ),
                      ),
                    ),
                  SizedBox(width: 14,),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                        decoration: BoxDecoration(
                          color: AppColors.primaryClr,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        width: 61,
                        height: 24,
                        child: Center(child: Text(  items[index]["type"] == "found" ? "Found" : "Lost", style: AppStyles.style11Bold.copyWith(color: AppColors.whiteClr),)),
                        ),
                        SizedBox(height: 4,),
                        Text(items[index]["title"] ?? "No title", style: AppStyles.style16Bold, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(items[index]["location"] ?? "No location", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr), maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(items[index]["date"] ?? "Unknown date", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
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