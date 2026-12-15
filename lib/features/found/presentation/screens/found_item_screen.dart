import 'dart:developer';

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/core/widgets/search_text_field.dart';
import 'package:amana/features/authentication/data/services/firestore_service.dart';
import 'package:amana/features/home/presentation/screens/item_details_screen.dart';
import 'package:amana/features/reporting/presentation/screens/report_item.dart';
import 'package:flutter/material.dart';

class FoundItemScreen extends StatefulWidget {
  const FoundItemScreen({super.key});

  @override
  State<FoundItemScreen> createState() => _FoundItemScreenState();
}

class _FoundItemScreenState extends State<FoundItemScreen> {
  List<Map<String, dynamic>> items = [];
    bool isLoading = true;
    Future<void> loadItems() async {
      try {
        List<Map<String, dynamic>> data =
            await FirestoreService().getItems("found");
        if (!mounted) return;
        setState(() {
          items = data;
          isLoading = false;
        });
      } catch (e) {
        log("Error loading found items: $e");
        if (!mounted) return;
        setState(() {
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
                Text("Found items", style: AppStyles.style35ExtraBold,),
                Text("Someone’s missing piece might be here", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr),),
                SizedBox(height: 24,),
                SearchTextField(hintText: "Search found items",),
                SizedBox(height: 30,),
                Row(
                  children: [
                    Text("${items.length} items", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
                    Spacer(),
                    Text("Newest first", style: AppStyles.style14Bold.copyWith(color: AppColors.primaryClr)),
                  ],
                ),
                SizedBox(height: 18,),
                if (isLoading)
                  Center(child: CircularProgressIndicator())
                else if (items.isEmpty)
                  Center(child: Text("No found items yet"))
                else
                ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                separatorBuilder: (context, index) => SizedBox(height: 14,),
                itemCount: items.length,
                itemBuilder: ((context, index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => ItemDetailsScreen(item: items[index],)));
                    },
                    child: Card(
                    color: AppColors.whiteClr,
                    elevation: 2,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(color: AppColors.primaryClr, width: 1),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.network(
                              items[index]["imageUrl"] ?? "",
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                log("Image error: $error");
                                log("Image URL: ${items[index]["imageUrl"]}");
                                return Image.asset(
                                  "assets/images/Leather-wallet-photograph.png",
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                          ),
                          SizedBox(width: 14,),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primaryClr,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                width: 75,
                                height: 24,
                                child: Center(child: Text("Found", style: AppStyles.style11Bold,)),
                                ),
                                SizedBox(height: 4,),
                                Text(items[index]["title"] ?? "No title", style: AppStyles.style16Bold,),
                                Text(items[index]["location"] ?? "No location", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
                                Text( items[index]["createdAt"]?.toDate().toString() ?? "Unknown date", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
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
          ),
        ),
      ),
      Positioned(
        bottom: 115,
        right: 24,
        child: ElevatedButton.icon(
        onPressed: () {
          log("add pressed");
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ReportItem()),
          );
        },
        icon: Icon(Icons.add, size: 30, color: AppColors.whiteClr),
        label: Text(
          "Report found",
          style: AppStyles.style16ExtraBold.copyWith(color: AppColors.whiteClr),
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