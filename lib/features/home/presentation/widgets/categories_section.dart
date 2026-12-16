import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CategoriesSection extends StatefulWidget {
  const CategoriesSection({
    super.key,
    required this.onCategorySelected,
    this.selectedCategory = "All",
  });

  final Function(String) onCategorySelected;
  final String selectedCategory;

  @override
  State<CategoriesSection> createState() => _CategoriesSectionState();
}

class _CategoriesSectionState extends State<CategoriesSection> {
  final List<Map<String, String>> categories = [
    {'icon': 'assets/icons/all.svg', 'name': 'All'},
    {'icon': 'assets/icons/electronics.svg', 'name': 'Electronics'},
    {'icon': 'assets/icons/keys.svg', 'name': 'Keys'},
    {'icon': 'assets/icons/accessories.svg', 'name': 'Accessories'},
    {'icon': 'assets/icons/bags.svg', 'name': 'Bags'},
    {'icon': 'assets/icons/documents.svg', 'name': 'Documents'},
    {'icon': 'assets/icons/wallets.svg', 'name': 'Wallets'},
    {'icon': 'assets/icons/clothing.svg', 'name': 'Clothings'},
  ];

  void _showAllCategories() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.whiteClr,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  "Explore categories",
                  style: AppStyles.style18ExtraBold,
                ),
              ),
              ...categories.map(
                (category) => ListTile(
                  leading: SvgPicture.asset(
                    category["icon"]!,
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      AppColors.primaryClr,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: Text(category["name"]!),
                  trailing: widget.selectedCategory == category["name"]
                      ? Icon(Icons.check, color: AppColors.primaryClr)
                      : null,
                  onTap: () {
                    widget.onCategorySelected(category["name"]!);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = categories.indexWhere(
      (category) => category["name"] == widget.selectedCategory,
    );
    return Column(
      children: [
        Row(
          children: [
            Text("Explore Categories", style: AppStyles.style18ExtraBold),
            Spacer(),
            TextButton(
              onPressed: _showAllCategories,
              child: Text(
                "See all",
                style: AppStyles.style14Bold.copyWith(
                  color: AppColors.primaryClr,
                ),
              ),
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
                onTap: () =>
                    widget.onCategorySelected(categories[index]["name"]!),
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
                            selectedIndex == index
                                ? Colors.white
                                : AppColors.primaryClr,
                            BlendMode.srcIn,
                          ),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      categories[index]["name"]!,
                      style: TextStyle(
                        color: selectedIndex == index
                            ? AppColors.primaryClr
                            : AppColors.textSecondaryClr,
                      ),
                    ),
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
