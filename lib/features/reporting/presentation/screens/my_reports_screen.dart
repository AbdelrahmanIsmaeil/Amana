import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/features/authentication/data/services/firestore_service.dart";
import "package:amana/features/home/presentation/screens/item_details_screen.dart";
import "package:amana/features/reporting/data/services/report_service.dart";
import "package:amana/features/reporting/presentation/screens/owner_report_details_screen.dart";
import "package:amana/features/reporting/presentation/widgets/lost_found_toggle.dart";
import "package:dio/dio.dart";
import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  late int selectedTab = widget.initialTab;
  List<Map<String, dynamic>> reports = [];
  List<Map<String, dynamic>> claims = [];
  bool isReportsLoading = true;
  bool isClaimsLoading = true;
  String? reportsError;
  String? claimsError;
  final Set<String> cancellingClaimIds = {};

  @override
  void initState() {
    super.initState();
    loadReports();
    loadClaims();
  }

  Future<void> loadReports() async {
    setState(() {
      isReportsLoading = true;
      reportsError = null;
    });

    try {
      final data = await ReportService().getMyReports();

      if (!mounted) return;

      setState(() {
        reports = data;
        isReportsLoading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;

      setState(() {
        reportsError = error.message ?? "Could not load your reports.";
        isReportsLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        reportsError = error.toString();
        isReportsLoading = false;
      });
    }
  }

  Future<void> loadClaims() async {
    setState(() {
      isClaimsLoading = true;
      claimsError = null;
    });
    try {
      final data = await FirestoreService().getMyClaims();
      if (!mounted) return;
      setState(() {
        claims = data;
        isClaimsLoading = false;
      });
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() {
        claimsError = error.message ?? "Could not load your claims.";
        isClaimsLoading = false;
      });
    }
  }

  Future<void> _cancelClaim(Map<String, dynamic> claim) async {
    final claimId = claim["id"]?.toString();
    if (claimId == null || claimId.isEmpty) return;

    setState(() => cancellingClaimIds.add(claimId));
    try {
      await FirestoreService().cancelClaim(claimId);
      if (!mounted) return;
      setState(() {
        claim["status"] = "cancelled";
        cancellingClaimIds.remove(claimId);
      });
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text("Claim cancelled"),
          content: Text("Your claim has been cancelled."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text("Done"),
            ),
          ],
        ),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() => cancellingClaimIds.remove(claimId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message ?? "Could not cancel this claim."),
        ),
      );
    }
  }

  void _openItemDetails(Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ItemDetailsScreen(item: item)),
    );
  }

  Future<void> _openReportDetails(Map<String, dynamic> item) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => OwnerReportDetailsScreen(item: item),
      ),
    );
    if (deleted == true && mounted) await loadReports();
  }

  Future<void> _showHandoverDetails(Map<String, dynamic> claim) async {
    final rawItem = claim["itemData"];
    final item = rawItem is Map<String, dynamic> ? rawItem : null;
    final location = item?["location"]?.toString().trim();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text("Handover details"),
        content: Text(
          location?.isNotEmpty == true
              ? "Your claim was approved. Arrange a safe handover near $location."
              : "Your claim was approved. Contact the finder to arrange a safe handover.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text("Done"),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic>? _itemForClaim(Map<String, dynamic> claim) {
    final rawItem = claim["itemData"];
    if (rawItem is Map<String, dynamic>) return rawItem;
    return null;
  }

  Color _claimStatusColor(String status) {
    switch (status) {
      case "approved":
        return const Color(0xFF31D1AE);
      case "rejected":
        return AppColors.errorClr;
      case "cancelled":
        return AppColors.textSecondaryClr;
      case "returned":
        return AppColors.successClr;
      default:
        return AppColors.warningClr;
    }
  }

  String _claimStatusLabel(String status) {
    switch (status) {
      case "approved":
        return "Approved";
      case "rejected":
        return "Rejected";
      case "cancelled":
        return "Cancelled";
      case "returned":
        return "Returned";
      default:
        return "Pending";
    }
  }

  String _claimDescription(String status) {
    switch (status) {
      case "approved":
        return "You’re one step closer to a reunion.";
      case "rejected":
        return "The ownership details did not match.";
      case "cancelled":
        return "You cancelled this claim.";
      case "returned":
        return "Your item is back in safe hands.";
      default:
        return "Waiting for the finder’s review.";
    }
  }

  Widget _itemImage(Map<String, dynamic> item, Color color) {
    final imageUrl = item["imageUrl"]?.toString() ?? "";
    if (imageUrl.isEmpty) {
      return Icon(Icons.image_not_supported_outlined, size: 38, color: color);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.network(
        imageUrl,
        width: 82,
        height: 82,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            Icon(Icons.image_not_supported_outlined, size: 38, color: color),
      ),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> item) {
    final isFound = item["type"] == "found";
    final rawStatus = item["status"]?.toString() ?? "unknown";
    final status = switch (rawStatus) {
      "active" => "Open",
      "pending_handover" => "Pending",
      "returned" => "Returned",
      _ => rawStatus,
    };
    final statusColor = switch (rawStatus) {
      "pending_handover" => AppColors.warningClr,
      "returned" => AppColors.successClr,
      _ => AppColors.primaryClr,
    };

    return _buildCard(
      item: item,
      status: status,
      statusColor: statusColor,
      description:
          "${isFound ? "Found" : "Lost"} · ${item["location"] ?? "No location"}",
      actionLabel: "View report",
      onAction: () => _openReportDetails(item),
      footer: item["category"]?.toString() ?? "No category",
    );
  }

  Widget _buildClaimCard(Map<String, dynamic> claim) {
    final status = claim["status"]?.toString().toLowerCase() ?? "pending";
    final statusColor = _claimStatusColor(status);
    final claimId = claim["id"]?.toString() ?? "";
    final isCancelling = cancellingClaimIds.contains(claimId);

    String actionLabel;
    VoidCallback? onAction;
    if (status == "pending") {
      actionLabel = isCancelling ? "Cancelling..." : "Cancel claim";
      onAction = isCancelling ? null : () => _cancelClaim(claim);
    } else if (status == "approved") {
      actionLabel = "View handover details";
      onAction = () => _showHandoverDetails(claim);
    } else {
      actionLabel = "View item";
      final item = _itemForClaim(claim);
      onAction = item == null ? null : () => _openItemDetails(item);
    }

    return _buildCard(
      item: claim,
      status: _claimStatusLabel(status),
      statusColor: statusColor,
      description: _claimDescription(status),
      actionLabel: actionLabel,
      onAction: onAction,
      isLoading: isCancelling,
    );
  }

  Widget _buildCard({
    required Map<String, dynamic> item,
    required String status,
    required Color statusColor,
    required String description,
    required String actionLabel,
    required VoidCallback? onAction,
    String? footer,
    bool isLoading = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteClr,
        border: Border.all(color: AppColors.primaryClr, width: 1.5),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceClr,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: _itemImage(item, statusColor),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item["title"]?.toString() ?? "Unknown item",
                        style: AppStyles.style16Bold,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              status,
                              style: AppStyles.style12Medium.copyWith(
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              description,
              style: AppStyles.style14Regular.copyWith(
                color: AppColors.skipClr,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: AppColors.primaryClr,
                ),
                child: isLoading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primaryClr,
                        ),
                      )
                    : Text(actionLabel),
              ),
            ),
            if (footer != null) ...[
              Divider(color: AppColors.dividerClr),
              Text(
                footer,
                style: AppStyles.style14Medium.copyWith(
                  color: AppColors.primaryClr,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildList({
    required bool isLoading,
    required String? error,
    required List<Map<String, dynamic>> items,
    required Widget Function(Map<String, dynamic>) itemBuilder,
    required String emptyMessage,
    required Future<void> Function() onRetry,
  }) {
    if (isLoading) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(color: AppColors.primaryClr),
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          children: [
            Text(error, textAlign: TextAlign.center),
            TextButton(onPressed: onRetry, child: Text("Try again")),
          ],
        ),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(emptyMessage, style: AppStyles.style14Medium),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) => SizedBox(height: 12),
      itemBuilder: (context, index) => itemBuilder(items[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isReports = selectedTab == 0;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 45, 24, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Your Amana",
                style: AppStyles.style35ExtraBold.copyWith(
                  color: AppColors.titleContainerClr,
                ),
              ),
              Text(
                "Every report is a chance to reconnect",
                style: AppStyles.style12Medium.copyWith(
                  color: AppColors.skipClr,
                ),
              ),
              SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: LostFoundToggle(
                  first: "My reports",
                  second: "My claims",
                  initialValue: isReports ? "lost" : "found",
                  onChanged: (value) =>
                      setState(() => selectedTab = value == "lost" ? 0 : 1),
                ),
              ),
              SizedBox(height: 30),
              _buildList(
                isLoading: isReports ? isReportsLoading : isClaimsLoading,
                error: isReports ? reportsError : claimsError,
                items: isReports ? reports : claims,
                itemBuilder: isReports ? _buildReportCard : _buildClaimCard,
                emptyMessage: isReports ? "No reports yet" : "No claims yet",
                onRetry: isReports ? loadReports : loadClaims,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
