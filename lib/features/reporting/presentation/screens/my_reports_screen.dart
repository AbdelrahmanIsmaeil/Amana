import "dart:developer";

import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/features/authentication/data/services/firestore_service.dart";
import "package:amana/features/reporting/presentation/widgets/lost_found_toggle.dart";
import "package:flutter/material.dart";

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  int selectedTab = 0;

 List<Map<String, dynamic>> reports = [];
  bool isLoading = true;

  Future<void> loadReports() async {
    try {
      final data = await FirestoreService().getMyItems();

      if (!mounted) return;

      setState(() {
        reports = data;
        isLoading = false;
      });
    } catch (e) {
      log("Error loading reports: $e");

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadReports();
    loadClaims();
  }

  List<Map<String, dynamic>> claims = [];
bool isClaimsLoading = true;

Future<void> loadClaims() async {
  try {
    log("Loading claims started");
    final data = await FirestoreService().getMyClaims();
    log("Claims loaded: ${data.length}");
    if (!mounted) return;

    setState(() {
      claims = data;
      isClaimsLoading = false;
    });
  } catch (e) {
    log("Error loading claims: $e");

    if (!mounted) return;

    setState(() {
      isClaimsLoading = false;
    });
  }
}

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
              if (isReports && isLoading ||
                    !isReports && isClaimsLoading)
                  Center(child: CircularProgressIndicator())
                else if (isReports && reports.isEmpty ||
                    !isReports && claims.isEmpty)
                  Center(child: Text(isReports ? "No reports yet" : "No claims yet"))
                else
                ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: isReports ? reports.length : claims.length,
                separatorBuilder: (context, index) => SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = isReports ? reports[index] : claims[index];
                  final String status = isReports
                      ? (item["status"] == "active" ? "Open" : item["status"] ?? "Unknown")
                      : item["status"] ?? "pending";
                  final Color statusColor = isReports
                      ? AppColors.primaryClr
                      : status == "approved"
                          ? Colors.green
                          : status == "rejected"
                              ? Colors.red
                              : Colors.orange;
                  final IconData itemIcon = isReports
                      ? (item["type"] == "found" ? Icons.search : Icons.report)
                      : Icons.assignment;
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
                                child: isReports &&
                                item["imageUrl"] != null &&
                                item["imageUrl"].toString().isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: Image.network(
                                      item["imageUrl"],
                                      width: 82,
                                      height: 82,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Icon(Icons.image_not_supported, size: 38, color: statusColor);
                                      },
                                    ),
                                  )
                                : Icon(itemIcon, size: 38, color: statusColor),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item["title"] ?? "No title", style: AppStyles.style16Bold),
                                    SizedBox(height: 8),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                      decoration: BoxDecoration(color: statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(width: 7, height: 7, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                                          SizedBox(width: 6),
                                          Text(status, style: AppStyles.style12Medium.copyWith(color: statusColor)),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(isReports
                                    ? "${item["type"] == "found" ? "Found" : "Lost"} · ${item["location"] ?? "No location"}"
                                    : item["message"] ?? "No details", style: AppStyles.style12Medium.copyWith(color: AppColors.skipClr)),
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
                                  child: Text(item["category"] ?? "No category", style: AppStyles.style14Medium.copyWith(color: AppColors.primaryClr)),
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
                              child: Text("Claim submitted", style: AppStyles.style12Medium.copyWith(color: AppColors.primaryClr)),),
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