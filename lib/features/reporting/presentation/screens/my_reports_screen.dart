import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/features/reporting/presentation/widgets/lost_found_toggle.dart";
import "package:flutter/material.dart";

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  int selectedTab = 0;

  final List<Map<String, dynamic>> reports = [
    {"title": "Leather wallet", "status": "Open", "location": "Found · King Salman Library", "footer": "2 claims to review", "icon": Icons.account_balance_wallet, "color": AppColors.primaryClr},
    {"title": "Navy backpack", "status": "Pending", "location": "Lost · Cafe", "footer": "No claims yet · Edit report", "icon": Icons.backpack, "color": Colors.orange},
    {"title": "House keys", "status": "Returned", "location": "Found · Park", "footer": "Back in safe hands · 10 Feb", "icon": Icons.key, "color": Colors.green},
  ];

  final List<Map<String, dynamic>> claims = [
    {"title": "Leather wallet", "status": "Pending", "description": "Waiting for the finder's review.", "action": "Cancel claim", "icon": Icons.account_balance_wallet, "color": Colors.orange},
    {"title": "Cream headphones", "status": "Approved", "description": "You're one step closer to a reunion.", "action": "View handover details", "icon": Icons.headphones, "color": Colors.green},
    {"title": "House keys", "status": "Rejected", "description": "The ownership details did not match.", "action": "View item", "icon": Icons.key, "color": Colors.red},
  ];

  @override
  Widget build(BuildContext context) {
    final bool isReports = selectedTab == 0;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 45, 24, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Your Amana", style: AppStyles.style35ExtraBold.copyWith(color: AppColors.titleContainerClr)),
              Text("Every report is a chance to reconnect", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
              SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: LostFoundToggle(
                  first: "My reports",
                  second: "My claims",
                  onChanged: (value) => setState(() => selectedTab = value == "lost" ? 0 : 1),
                ),
              ),
              SizedBox(height: 30),
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: isReports ? reports.length : claims.length,
                separatorBuilder: (context, index) => SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = isReports ? reports[index] : claims[index];
                  final Color statusColor = item["color"];

                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.whiteClr,
                      border: Border.all(color: AppColors.primaryClr, width: 2),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 82,
                                height: 82,
                                decoration: BoxDecoration(color: AppColors.surfaceClr, borderRadius: BorderRadius.circular(18)),
                                child: Icon(item["icon"], size: 38, color: statusColor),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item["title"], style: AppStyles.style16Bold),
                                    SizedBox(height: 8),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                      decoration: BoxDecoration(color: statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(width: 7, height: 7, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                                          SizedBox(width: 6),
                                          Text(item["status"], style: AppStyles.style12Medium.copyWith(color: statusColor)),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(isReports ? item["location"] : item["description"], style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isReports)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(item["footer"], style: AppStyles.style14Medium.copyWith(color: AppColors.primaryClr)),
                                ),
                                Icon(Icons.arrow_forward_ios, size: 16),
                              ],
                            ),
                          )
                        else
                          Padding(
                            padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(item["action"], style: AppStyles.style12Medium.copyWith(color: AppColors.primaryClr)),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}