import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/features/authentication/data/services/firestore_service.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";

class ReviewClaimsScreen extends StatefulWidget {
  const ReviewClaimsScreen({super.key, required this.item});

  final Map<String, dynamic> item;

  @override
  State<ReviewClaimsScreen> createState() => _ReviewClaimsScreenState();
}

class _ReviewClaimsScreenState extends State<ReviewClaimsScreen> {
  late final String reportId = widget.item["id"]?.toString() ?? "";
  List<Map<String, dynamic>> claims = [];
  bool isLoading = true;
  String? error;
  late bool isReturned;
  final Set<String> workingClaimIds = {};

  Map<String, dynamic>? get approvedClaim {
    for (final claim in claims) {
      final status = claim["status"]?.toString().toLowerCase();
      if (status == "approved" || status == "returned") {
        return claim;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    isReturned = widget.item["status"]?.toString() == "returned";
    _loadClaims();
  }

  Future<void> _loadClaims() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final result = await FirestoreService().getClaimsForItem(reportId);
      if (!mounted) return;
      setState(() {
        claims = result;
        isLoading = false;
      });
    } on FirebaseException catch (exception) {
      if (!mounted) return;
      setState(() {
        error = exception.message ?? "Could not load claims.";
        isLoading = false;
      });
    }
  }

  Future<void> _review(Map<String, dynamic> claim, String status) async {
    final claimId = claim["id"]?.toString() ?? "";
    if (claimId.isEmpty || reportId.isEmpty) return;
    setState(() => workingClaimIds.add(claimId));
    try {
      await FirestoreService().reviewClaim(
        reportId: reportId,
        claimId: claimId,
        status: status,
      );
      if (!mounted) return;
      setState(() {
        claim["status"] = status;
        workingClaimIds.remove(claimId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == "approved" ? "Claim approved" : "Claim rejected",
          ),
        ),
      );
    } on FirebaseException catch (exception) {
      if (!mounted) return;
      setState(() => workingClaimIds.remove(claimId));
      await _showFeedback(
        title: "Couldn't review claim",
        message: exception.message ?? "Please try again.",
        buttonLabel: "Done",
      );
    }
  }

  Future<void> _markReturned() async {
    final claim = approvedClaim;
    final claimId = claim?["id"]?.toString() ?? "";
    if (claim == null || claimId.isEmpty || reportId.isEmpty) return;
    setState(() => workingClaimIds.add(claimId));
    try {
      await FirestoreService().markItemReturned(
        reportId: reportId,
        claimId: claimId,
      );
      if (!mounted) return;
      setState(() {
        claim["status"] = "returned";
        isReturned = true;
        workingClaimIds.remove(claimId);
      });
      await _showFeedback(
        title: "Item returned",
        message: "Another little reunion, made possible by a little trust.",
        buttonLabel: "Done",
      );
    } on FirebaseException catch (exception) {
      if (!mounted) return;
      setState(() => workingClaimIds.remove(claimId));
      await _showFeedback(
        title: "Couldn't update report",
        message: exception.message ?? "Please try again.",
        buttonLabel: "Done",
      );
    }
  }

  Future<void> _showFeedback({
    required String title,
    required String message,
    required String buttonLabel,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 34),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppStyles.style18ExtraBold.copyWith(
                  color: AppColors.titleContainerClr,
                ),
              ),
              SizedBox(height: 12),
              Text(
                message,
                style: AppStyles.style12Medium.copyWith(
                  color: AppColors.skipClr,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryClr,
                    foregroundColor: AppColors.whiteClr,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(buttonLabel, style: AppStyles.style14SemiBold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case "approved":
        return AppColors.successClr;
      case "rejected":
        return AppColors.errorClr;
      case "returned":
        return AppColors.primaryClr;
      default:
        return AppColors.warningClr;
    }
  }

  String _statusLabel(String status) {
    if (status.isEmpty) return "Pending";
    return "${status[0].toUpperCase()}${status.substring(1)}";
  }

  Widget _itemSummary() {
    final imageUrl = widget.item["imageUrl"]?.toString() ?? "";
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.whiteClr,
        border: Border.all(color: AppColors.primaryClr.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imageUrl.isEmpty
                ? Container(
                    width: 52,
                    height: 52,
                    color: AppColors.surfaceClr,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.skipClr,
                    ),
                  )
                : Image.network(
                    imageUrl,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (context, exception, stackTrace) => Container(
                      width: 52,
                      height: 52,
                      color: AppColors.surfaceClr,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColors.skipClr,
                      ),
                    ),
                  ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item["title"]?.toString() ?? "Your found item",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.style14Bold.copyWith(
                    color: AppColors.titleContainerClr,
                  ),
                ),
                SizedBox(height: 5),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryClr,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Found",
                    style: AppStyles.style11Bold.copyWith(
                      color: AppColors.whiteClr,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _submittedAt(Object? value) {
    DateTime? date;
    if (value is Timestamp) date = value.toDate();
    if (value is DateTime) date = value;
    if (date == null) return "";

    final now = DateTime.now();
    final time =
        "${date.hour % 12 == 0 ? 12 : date.hour % 12}:"
        "${date.minute.toString().padLeft(2, "0")} "
        "${date.hour >= 12 ? "PM" : "AM"}";
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    if (isToday) return "Submitted today · $time";
    return "Submitted ${date.day} ${_monthName(date.month)} · $time";
  }

  String _monthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month - 1];
  }

  Widget _claimCard(Map<String, dynamic> claim) {
    final status = claim["status"]?.toString().toLowerCase() ?? "pending";
    final claimId = claim["id"]?.toString() ?? "";
    final isWorking = workingClaimIds.contains(claimId);
    final details = claim["details"]?.toString().trim() ?? "";
    final submittedAt = _submittedAt(claim["createdAt"]);
    final hasApprovedClaim = approvedClaim != null;
    final canApprove =
        !hasApprovedClaim && !isReturned && status == "pending" && !isWorking;

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.whiteClr,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.titleContainerClr.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person_outline,
                size: 19,
                color: AppColors.titleContainerClr,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  claim["claimantName"]?.toString() ?? "Amana member",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.style13SemiBold.copyWith(
                    color: AppColors.titleContainerClr,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(status).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _statusLabel(status),
                  style: AppStyles.style11Bold.copyWith(
                    color: _statusColor(status),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 9),
          Text(
            "“${details.isEmpty ? "No ownership details were provided." : details}”",
            style: AppStyles.style12Regular.copyWith(
              color: AppColors.skipClr,
              height: 1.45,
            ),
          ),
          if (submittedAt.isNotEmpty) ...[
            SizedBox(height: 7),
            Text(
              submittedAt,
              style: AppStyles.style11Bold.copyWith(
                color: AppColors.textSecondaryClr,
              ),
            ),
          ],
          if (status == "pending" && !isReturned) ...[
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: canApprove
                        ? () => _review(claim, "approved")
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryClr,
                      foregroundColor: AppColors.whiteClr,
                      minimumSize: Size(0, 38),
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: Text(
                      "Approve",
                      style: AppStyles.style12Medium.copyWith(
                        color: AppColors.whiteClr,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isWorking
                        ? null
                        : () => _review(claim, "rejected"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryClr,
                      side: BorderSide(color: AppColors.primaryClr),
                      minimumSize: Size(0, 38),
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: Text(
                      "Reject",
                      style: AppStyles.style12Medium.copyWith(
                        color: AppColors.primaryClr,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (isWorking)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(color: AppColors.primaryClr),
              ),
            if (hasApprovedClaim)
              Padding(
                padding: EdgeInsets.only(top: 7),
                child: Text(
                  "Another claim has already been approved.",
                  style: AppStyles.style11Bold.copyWith(
                    color: AppColors.textSecondaryClr,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _bottomAction() {
    final claim = approvedClaim;
    final isWorking =
        claim != null && workingClaimIds.contains(claim["id"]?.toString());
    final canReturn = claim != null && !isReturned && !isWorking;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 8, 22, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isReturned ? "This item has been returned." : "Verify a unique detail before approving. Arrange a handover in a public place.",
              textAlign: TextAlign.center,
              style: AppStyles.style11Bold.copyWith(
                color: AppColors.skipClr,
                height: 1.4,
              ),
            ),
            SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: canReturn ? _markReturned : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryClr,
                  disabledBackgroundColor: AppColors.primaryLightClr,
                  foregroundColor: AppColors.whiteClr,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: isWorking
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.whiteClr,
                        ),
                      )
                    : Text(
                        "Mark as returned",
                        style: AppStyles.style12Medium.copyWith(
                          color: canReturn
                              ? AppColors.whiteClr
                              : AppColors.skipClr,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new, color: AppColors.primaryClr),
        ),
        title: Text("Your found report", style: AppStyles.style18ExtraBold),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(22, 6, 22, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _itemSummary(),
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Claims to review",
                            style: AppStyles.style16Bold.copyWith(
                              color: AppColors.titleContainerClr,
                            ),
                          ),
                        ),
                        Text(
                          "${claims.length} ${claims.length == 1 ? "claim" : "claims"}",
                          style: AppStyles.style11Bold.copyWith(
                            color: AppColors.textSecondaryClr,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Expanded(
                      child: isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryClr,
                              ),
                            )
                          : error != null
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(error!, textAlign: TextAlign.center),
                                  TextButton(
                                    onPressed: _loadClaims,
                                    child: Text("Try again"),
                                  ),
                                ],
                              ),
                            )
                          : claims.isEmpty
                          ? Center(
                              child: Text(
                                "No claims to review yet.",
                                style: AppStyles.style14Medium.copyWith(
                                  color: AppColors.skipClr,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: claims.length,
                              separatorBuilder: (context, index) =>
                                  SizedBox(height: 10),
                              itemBuilder: (context, index) =>
                                  _claimCard(claims[index]),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            if (!isLoading && error == null && claims.isNotEmpty)
              _bottomAction(),
          ],
        ),
      ),
    );
  }
}
