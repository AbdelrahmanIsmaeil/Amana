import 'dart:developer';

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/core/utils/item_filters.dart';
import 'package:amana/core/widgets/search_text_field.dart';
import 'package:amana/features/authentication/data/services/firestore_service.dart';
import 'package:amana/features/home/presentation/screens/item_details_screen.dart';
import 'package:amana/features/lost/presentation/widgets/empty_lost_items.dart';
import 'package:amana/features/lost/presentation/widgets/no_internet.dart';
import 'package:amana/features/lost/presentation/widgets/no_search_results.dart';
import 'package:amana/features/reporting/data/services/report_service.dart';
import 'package:amana/features/reporting/presentation/screens/report_item.dart';
import 'package:flutter/material.dart';

class LostItemScreen extends StatefulWidget {
  const LostItemScreen({super.key, required this.onBack});

  final void Function()? onBack;

  @override
  State<LostItemScreen> createState() => _LostItemScreenState();
}

class _LostItemScreenState extends State<LostItemScreen> {
  List<Map<String, dynamic>> items = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = "";
  String selectedCategory = "All";
  final TextEditingController searchController = TextEditingController();
  LostItemsState currentState = LostItemsState.items;

  List<Map<String, dynamic>> get filteredItems => items
      .where(
        (item) =>
            itemMatchesCategory(item, selectedCategory) &&
            itemMatchesSearch(item, searchQuery),
      )
      .toList();

  Future<void> loadItems() async {
    log("Loading lost items...");
    try {
      List<Map<String, dynamic>> data = await ReportService().getLostReports();
      log("Items loaded: ${data.length}");
      log("Returned types: ${data.map((item) => item["type"]).toList()}");
      log("Returned items: ${data.map((item) => item["title"]).toList()}");
      if (!mounted) return;
      setState(() {
        items = data;
        currentState = items.isEmpty
            ? LostItemsState.empty
            : LostItemsState.items;
        isLoading = false;
      });
    } catch (e) {
      log("Error loading lost items: $e");
      if (!mounted) return;
      setState(() {
        currentState = LostItemsState.noInternet;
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
              onPressed: widget.onBack,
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
                    Text("Lost items", style: AppStyles.style35ExtraBold),
                    Text(
                      "Help a little hope find its owner",
                      style: AppStyles.style12Medium.copyWith(
                        color: AppColors.skipClr,
                      ),
                    ),
                    SizedBox(height: 24),
                    SearchTextField(
                      hintText: "Search lost items",
                      controller: searchController,
                      onChanged: (value) => setState(() => searchQuery = value),
                      filterOptions: itemCategories,
                      selectedFilter: selectedCategory,
                      onFilterChanged: (value) =>
                          setState(() => selectedCategory = value),
                    ),
                    if (isLoading)
                      Center(child: CircularProgressIndicator())
                    else if (currentState == LostItemsState.noInternet)
                      NoInternet(
                        onRetry: loadItems,
                        imagePath: "assets/icons/no_internet_connection.svg",
                      )
                    else if (currentState == LostItemsState.empty)
                      EmptyLostItems(
                        onReport: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ReportItem()),
                        ),
                        imagePath: "assets/icons/no_lost_items.svg",
                      )
                    else if (currentState == LostItemsState.items &&
                        filteredItems.isEmpty)
                      NoSearchResults(
                        onClear: clearFilters,
                        imagePath: "assets/icons/no_items_found.svg",
                      )
                    else if (currentState == LostItemsState.items)
                      Column(
                        children: [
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
                          ListView.separated(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            separatorBuilder: (context, index) =>
                                SizedBox(height: 8),
                            itemCount: filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              return GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ItemDetailsScreen(item: item),
                                  ),
                                ),
                                child: Card(
                                  color: AppColors.whiteClr,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    side: BorderSide(
                                      color: AppColors.primaryClr,
                                      width: 1,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 90,
                                          height: 90,
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                            child: Image.network(
                                              item["imageUrl"] ?? "",
                                              fit: BoxFit.fill,
                                              width: double.infinity,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => Image.asset(
                                                    "assets/images/wallet.webp",
                                                    fit: BoxFit.cover,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: AppColors.infoClr,
                                                  borderRadius:
                                                      BorderRadius.circular(24),
                                                ),
                                                width: 61,
                                                height: 24,
                                                child: Center(
                                                  child: Text(
                                                    "Lost",
                                                    style:
                                                        AppStyles.style11Bold,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                item["title"] ?? "No title",
                                                style: AppStyles.style16Bold,
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 1,
                                              ),
                                              Text(
                                                item["location"] ??
                                                    "Unknown location",
                                                style: AppStyles.style12Medium
                                                    .copyWith(
                                                      color: AppColors.skipClr,
                                                    ),
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 1,
                                              ),
                                              Text(
                                                item["date"]?.toString() ??
                                                    "No date",
                                                style: AppStyles.style12Medium
                                                    .copyWith(
                                                      color: AppColors.skipClr,
                                                    ),
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 1,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 100,)
                        ],
                      ),
                  ],
                ),
              ),
            ),
            if (currentState == LostItemsState.items &&
                filteredItems.isNotEmpty)
              Positioned(
                bottom: 115,
                right: 24,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ReportItem()),
                    );
                  },
                  icon: Icon(Icons.add, size: 30, color: AppColors.whiteClr),
                  label: Text(
                    "Report lost",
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

enum LostItemsState { items, empty, noResults, noInternet }
