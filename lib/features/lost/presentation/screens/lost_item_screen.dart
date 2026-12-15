import 'dart:developer';

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/core/widgets/search_text_field.dart';
import 'package:amana/features/lost/presentation/widgets/empty_lost_items.dart';
import 'package:amana/features/lost/presentation/widgets/no_internet.dart';
import 'package:amana/features/lost/presentation/widgets/no_search_results.dart';
import 'package:amana/features/reporting/presentation/screens/report_item.dart';
import 'package:flutter/material.dart';

class LostItemScreen extends StatefulWidget {
  const LostItemScreen({super.key});

  @override
  State<LostItemScreen> createState() => _LostItemScreenState();
}

class _LostItemScreenState extends State<LostItemScreen> {
  LostItemsState currentState = LostItemsState.noInternet;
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
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Text("Lost items", style: AppStyles.style35ExtraBold,),
                Text("Help a little hope find its owner", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr),),
                SizedBox(height: 24,),
                SearchTextField(hintText: "Search lost items",),
                if (currentState == LostItemsState.items)
                Column(
                  children: [
                    SizedBox(height: 30),
                    Row(
                      children: [
                        Text("24 items - El tur", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
                        Spacer(),
                        Text("Newest first", style: AppStyles.style14Bold.copyWith(color: AppColors.primaryClr)),
                      ],
                    ),
                    SizedBox(height: 18),
                  ],
                ),
                if (currentState == LostItemsState.empty)
                  EmptyLostItems(
                    onReport: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ReportItem())),
                    imagePath: "assets/icons/no_lost_items.svg",
                  )
                else if (currentState == LostItemsState.noResults)
                  NoSearchResults(
                    onClear: () {},
                    imagePath: "assets/icons/no_items_found.svg",
                  )
                else if (currentState == LostItemsState.noInternet)
                  NoInternet(
                    onRetry: () {},
                    imagePath: "assets/icons/no_internet_connection.svg",
                  )
                else if (currentState == LostItemsState.items)
                ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                separatorBuilder: (context, index) => SizedBox(height: 8,),
                itemCount: 10,
                itemBuilder: ((context, index) {
                  return Card(
                  color: AppColors.whiteClr,
                  shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: AppColors.primaryClr, width: 1.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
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
                              color: AppColors.infoClr,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            width: 61,
                            height: 24,
                            child: Center(child: Text("Lost", style: AppStyles.style11Bold,)),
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
          "Report lost",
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

enum LostItemsState { items, empty, noResults, noInternet }