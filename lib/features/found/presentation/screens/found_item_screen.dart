import 'dart:developer';

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/core/utils/item_filters.dart';
import 'package:amana/core/widgets/search_text_field.dart';
import 'package:amana/features/home/presentation/screens/item_details_screen.dart';
import 'package:amana/features/lost/presentation/widgets/empty_lost_items.dart';
import 'package:amana/features/lost/presentation/widgets/no_internet.dart';
import 'package:amana/features/lost/presentation/widgets/no_search_results.dart';
import 'package:amana/features/reporting/data/services/report_service.dart';
import 'package:amana/features/reporting/presentation/screens/report_item.dart';
import 'package:flutter/material.dart';

class FoundItemScreen extends StatefulWidget {
  const FoundItemScreen({super.key, required this.onBack});

  final void Function()? onBack;

  @override
  State<FoundItemScreen> createState() => _FoundItemScreenState();
}

class _FoundItemScreenState extends State<FoundItemScreen> {
  List<Map<String, dynamic>> items = [];
  bool isLoading = true;
  String? loadError;
  String searchQuery = "";
  String selectedCategory = "All";
  final TextEditingController searchController = TextEditingController();

  bool get showReportButton =>
      !isLoading && loadError == null && items.isNotEmpty;

  List<Map<String, dynamic>> get filteredItems => items
      .where(
        (item) =>
            itemMatchesCategory(item, selectedCategory) &&
            itemMatchesSearch(item, searchQuery),
      )
      .toList();

  Future<void> loadItems() async {
    setState(() {
      isLoading = true;
      loadError = null;
    });
    try {
      final data = await ReportService().getFoundReports();
      if (!mounted) return;
      setState(() {
        items = data;
        isLoading = false;
      });
    } catch (error) {
      log("Error loading found items: $error");
      if (!mounted) return;
      setState(() {
        loadError = "Could not load found items. Please try again.";
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void clearFilters() {
    searchController.clear();
    setState(() {
      searchQuery = "";
      selectedCategory = "All";
    });
  }

  void handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.maybePop(context);
    }
  }

  Future<void> openReportForm() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (context) => ReportItem(initialType: "found")),
    );
    if (mounted) await loadItems();
  }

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
              onPressed: handleBack,
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Found items", style: AppStyles.style35ExtraBold),
                    Text(
                      "Someone’s missing piece might be here",
                      style: AppStyles.style12Medium.copyWith(
                        color: AppColors.skipClr,
                      ),
                    ),
                    SizedBox(height: 24),
                    SearchTextField(
                      hintText: "Search found items",
                      controller: searchController,
                      onChanged: (value) => setState(() => searchQuery = value),
                      filterOptions: itemCategories,
                      selectedFilter: selectedCategory,
                      onFilterChanged: (value) =>
                          setState(() => selectedCategory = value),
                    ),
                    if (!isLoading &&
                        loadError == null &&
                        items.isNotEmpty &&
                        filteredItems.isNotEmpty) ...[
                      SizedBox(height: 30),
                      Row(
                        children: [
                          Text(
                            "${filteredItems.length} items",
                            style: AppStyles.style12Medium.copyWith(
                              color: AppColors.skipClr,
                            ),
                          ),
                          Spacer(),
                          Text(
                            "Newest first",
                            style: AppStyles.style14Bold.copyWith(
                              color: AppColors.primaryClr,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 18),
                    ],
                    if (isLoading)
                      Center(child: CircularProgressIndicator())
                    else if (loadError != null)
                      NoInternet(
                        onRetry: loadItems,
                        imagePath: "assets/icons/no_internet_connection.svg",
                      )
                    else if (items.isEmpty)
                      EmptyLostItems(
                        itemType: "found",
                        onReport: openReportForm,
                        imagePath: "assets/icons/no_lost_items.svg",
                      )
                    else if (filteredItems.isEmpty)
                      NoSearchResults(
                        onClear: clearFilters,
                        imagePath: "assets/icons/no_items_found.svg",
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 14),
                        itemCount: filteredItems.length,
                        itemBuilder: ((context, index) {
                          final item = filteredItems[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ItemDetailsScreen(item: item),
                                ),
                              );
                            },
                            child: Card(
                              color: AppColors.whiteClr,
                              elevation: 2,
                              margin: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                                side: BorderSide(
                                  color: AppColors.primaryClr,
                                  width: 1,
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(18),
                                      child:
                                          item["imageUrl"] != null &&
                                              item["imageUrl"]
                                                  .toString()
                                                  .isNotEmpty
                                          ? Image.network(
                                              item["imageUrl"],
                                              width: 100,
                                              height: 100,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return Image.asset(
                                                      "assets/images/Leather-wallet-photograph.png",
                                                      width: 100,
                                                      height: 100,
                                                      fit: BoxFit.cover,
                                                    );
                                                  },
                                            )
                                          : Image.asset(
                                              "assets/images/Leather-wallet-photograph.png",
                                              width: 100,
                                              height: 100,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                    SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryClr,
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                            ),
                                            width: 75,
                                            height: 24,
                                            child: Center(
                                              child: Text(
                                                "Found",
                                                style: AppStyles.style11Bold,
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            item["title"] ?? "No title",
                                            style: AppStyles.style16Bold,
                                          ),
                                          Text(
                                            item["location"] ?? "No location",
                                            style: AppStyles.style12Medium
                                                .copyWith(
                                                  color: AppColors.skipClr,
                                                ),
                                          ),
                                          Text(
                                            item["date"]?.toString() ??
                                                "Unknown date",
                                            style: AppStyles.style12Medium
                                                .copyWith(
                                                  color: AppColors.skipClr,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    if (showReportButton) SizedBox(height: 150),
                  ],
                ),
              ),
            ),
            if (showReportButton)
              Positioned(
                bottom: 115,
                right: 24,
                child: ElevatedButton.icon(
                  onPressed: openReportForm,
                  icon: Icon(Icons.add, size: 30, color: AppColors.whiteClr),
                  label: Text(
                    "Report found",
                    style: AppStyles.style16ExtraBold.copyWith(
                      color: AppColors.whiteClr,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryClr,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
