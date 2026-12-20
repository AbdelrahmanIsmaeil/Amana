import 'dart:developer';

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/core/utils/item_filters.dart';
import 'package:amana/core/widgets/search_text_field.dart';
import 'package:amana/features/home/presentation/widgets/categories_section.dart';
import 'package:amana/features/home/presentation/widgets/circle_button.dart';
import 'package:amana/features/home/presentation/widgets/item_card.dart';
import 'package:amana/features/reporting/data/services/report_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onLostTap,
    required this.onFoundTap,
    required this.onProfileTap,
    this.reportService,
    this.userDisplayName,
  });

  final void Function()? onLostTap;
  final void Function()? onFoundTap;
  final void Function()? onProfileTap;
  final ReportService? reportService;
  final String? userDisplayName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = "All";
  String searchQuery = "";
  final TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> items = [];
  bool isLoading = true;
  String? loadError;

  Future<void> loadItems() async {
    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final service = widget.reportService ?? ReportService();
      final lostItems = await service.getLostReports();
      final foundItems = await service.getFoundReports();

      final data = <Map<String, dynamic>>[];
      data.addAll(lostItems);
      data.addAll(foundItems);

      if (!mounted) return;

      setState(() {
        items = data;
        isLoading = false;
      });

      log("Home Items Loaded: ${items.length}");
    } catch (e) {
      log("Error loading home items: $e");

      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = "Could not load items. Please try again.";
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  List<Map<String, dynamic>> get filteredItems {
    return items
        .where(
          (item) =>
              itemMatchesCategory(item, selectedCategory) &&
              itemMatchesSearch(item, searchQuery),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayName =
        (widget.userDisplayName ??
                FirebaseAuth.instance.currentUser?.displayName)
            ?.trim();
    final firstName = displayName?.isNotEmpty == true
        ? displayName!.split(RegExp(r"\s+")).first
        : "there";
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Good morning, $firstName",
                            style: AppStyles.style24Bold,
                          ),
                          Text(
                            "A little kindness goes a long way",
                            style: AppStyles.style12Medium.copyWith(
                              color: AppColors.textSecondaryClr,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: widget.onProfileTap,
                      child: CircleAvatar(
                        radius: 32,
                        backgroundColor: AppColors.scaffoldClr,
                        backgroundImage: AssetImage(
                          "assets/images/personal-profile.png",
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 28),
                SearchTextField(
                  hintText: "What are you looking for?",
                  controller: searchController,
                  onChanged: (value) => setState(() => searchQuery = value),
                  filterOptions: itemCategories,
                  selectedFilter: selectedCategory,
                  onFilterChanged: (value) =>
                      setState(() => selectedCategory = value),
                ),
                SizedBox(height: 18),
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
                      onTap: widget.onLostTap,
                    ),
                    SizedBox(width: 15),
                    CircleButton(
                      assetName: "assets/icons/back-hand.svg",
                      title: "Found",
                      subtitle: " Something?",
                      textColor: Colors.white,
                      iconColor: Colors.white,
                      color: AppColors.primaryClr,
                      onTap: widget.onFoundTap,
                    ),
                  ],
                ),
                SizedBox(height: 23),
                Text(
                  "Every item has a way home",
                  style: AppStyles.style12Medium.copyWith(
                    color: AppColors.skipClr,
                  ),
                ),
                SizedBox(height: 8),
                CategoriesSection(
                  selectedCategory: selectedCategory,
                  onCategorySelected: (category) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                ),
                if (isLoading)
                  CircularProgressIndicator(color: AppColors.primaryClr)
                else if (loadError != null)
                  Column(
                    children: [
                      Text(loadError!, textAlign: TextAlign.center),
                      TextButton(
                        onPressed: loadItems,
                        child: Text("Try again"),
                      ),
                    ],
                  )
                else if (filteredItems.isEmpty)
                  Column(
                    children: [
                      Text(
                        "No items match your search.",
                        style: AppStyles.style14Medium.copyWith(
                          color: AppColors.skipClr,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            searchQuery = "";
                            selectedCategory = "All";
                          });
                        },
                        child: Text("Clear search and filters"),
                      ),
                    ],
                  )
                else
                  ItemCard(
                    items: filteredItems,
                    onSeeAllTap: () {
                      searchController.clear();
                      setState(() {
                        searchQuery = "";
                        selectedCategory = "All";
                      });
                    },
                  ),
                SizedBox(height: 90),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
