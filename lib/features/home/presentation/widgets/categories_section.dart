import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CategoriesSection extends StatefulWidget {
  const CategoriesSection({super.key, required this.onCategorySelected});
  final Function(String) onCategorySelected;

  @override
  State<CategoriesSection> createState() => _CategoriesSectionState();
}

class _CategoriesSectionState extends State<CategoriesSection> {
  int selectedIndex = 0;
  final List<Map<String, String>> categories = [
    {
      'icon': 'assets/icons/all.svg',
      'name': 'All',
    },
    {
      'icon': 'assets/icons/electronics.svg',
      'name': 'Electronics',
    },
    {
      'icon': 'assets/icons/keys.svg',
      'name': 'Keys',
    },
    {
      'icon': 'assets/icons/accessories.svg',
      'name': 'Accessories',
    },
    {
      'icon': 'assets/icons/bags.svg',
      'name': 'Bags',
    },
    {
      'icon': 'assets/icons/documents.svg',
      'name': 'Documents',
    },
    {
      'icon': 'assets/icons/wallets.svg',
      'name': 'Wallets',
    },
    {
      'icon': 'assets/icons/clothing.svg',
      'name': 'Clothings',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text("Explore Categories", style: AppStyles.style18ExtraBold),
            Spacer(),
            TextButton(
              onPressed: () {},
              child: Text("See all", style: AppStyles.style14Bold.copyWith(color: AppColors.primaryClr)),
            ),
          ],
        ),
        SizedBox(
          height: 100,
          child: ListView.separated(
            separatorBuilder: (context, index) => SizedBox(width: 8),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                  widget.onCategorySelected(categories[index]["name"]!);
                },
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: selectedIndex == index
                              ? AppColors.primaryClr
                              : AppColors.whiteClr,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          width: 30,
                          height: 30,
                          categories[index]["icon"]!,
                          colorFilter: ColorFilter.mode(
                            selectedIndex == index ? Colors.white : AppColors.primaryClr,
                            BlendMode.srcIn,
                          ),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(categories[index]["name"]!, style: TextStyle(
                        color: selectedIndex == index
                            ? AppColors.primaryClr
                            : AppColors.textSecondaryClr,)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}