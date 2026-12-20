import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/features/authentication/data/services/firestore_service.dart";
import "package:amana/features/reporting/data/services/report_service.dart";
import "package:amana/features/reporting/presentation/screens/report_item.dart";
import "package:amana/features/reporting/presentation/screens/review_claims_screen.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:dio/dio.dart";
import "package:flutter/material.dart";

class OwnerReportDetailsScreen extends StatefulWidget {
  const OwnerReportDetailsScreen({super.key, required this.item});

  final Map<String, dynamic> item;

  @override
  State<OwnerReportDetailsScreen> createState() =>
      _OwnerReportDetailsScreenState();
}

class _OwnerReportDetailsScreenState extends State<OwnerReportDetailsScreen> {
  late Map<String, dynamic> item = Map<String, dynamic>.from(widget.item);
  bool isDeleting = false;

  String get itemId => item["id"]?.toString() ?? "";

  Future<void> _editReport() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ReportItem(item: item)),
    );
    if (updated != true || !mounted) return;

    try {
      final refreshed = await FirestoreService().getItemById(itemId);
      if (!mounted) return;
      if (refreshed == null) {
        Navigator.pop(context, true);
        return;
      }
      setState(() => item = refreshed);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      await _showFeedback(
        title: "Couldn't load report",
        message: error.message ?? "Please try again.",
        buttonLabel: "Done",
      );
    }
  }

  Future<bool> _confirmDelete() async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text("Delete this report?"),
            content: Text(
              "This will permanently remove this report. You can't undo this action.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.errorClr,
                ),
                child: Text("Delete"),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _deleteReport() async {
    if (!await _confirmDelete() || !mounted) return;

    setState(() => isDeleting = true);

    try {
      await ReportService().deleteReport(itemId);

      if (!mounted) return;

      await _showFeedback(
        title: "Report deleted",
        message: "Your report has been permanently deleted.",
        buttonLabel: "Done",
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } on DioException catch (error) {
      if (!mounted) return;

      setState(() => isDeleting = false);

      await _showFeedback(
        title: "Couldn't delete report",
        message: error.message ?? "Please try again.",
        buttonLabel: "Done",
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => isDeleting = false);

      await _showFeedback(
        title: "Couldn't delete report",
        message: "Please try again.",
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
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    final imageUrl = item["imageUrl"]?.toString() ?? "";
    if (imageUrl.isEmpty) {
      return Container(
        height: 245,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceClr,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 54,
          color: AppColors.skipClr,
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Image.network(
        imageUrl,
        height: 245,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: 245,
          color: AppColors.surfaceClr,
          child: Icon(Icons.image_not_supported_outlined, size: 54),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFound = item["type"]?.toString() == "found";
    final status = item["status"]?.toString() ?? "active";
    final statusLabel = switch (status) {
      "active" => "Open",
      "pending_handover" => "Pending handover",
      "returned" => "Returned",
      _ => status,
    };
    final statusColor = switch (status) {
      "pending_handover" => AppColors.warningClr,
      "returned" => AppColors.successClr,
      _ => AppColors.primaryClr,
    };
    final location = item["location"]?.toString() ?? "Location not provided";
    final description = item["description"]?.toString() ?? "No description";

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new, color: AppColors.primaryClr),
        ),
        title: Text("Your report", style: AppStyles.style24ExtraBold),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImage(),
              SizedBox(height: 22),
              Text(
                item["title"]?.toString() ?? "Untitled item",
                style: AppStyles.style24Bold.copyWith(
                  color: AppColors.titleContainerClr,
                ),
              ),
              SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  _statusChip(isFound ? "Found" : "Lost", AppColors.infoClr),
                  _statusChip(statusLabel, statusColor),
                ],
              ),
              SizedBox(height: 20),
              Text(
                description,
                style: AppStyles.style14Regular.copyWith(
                  color: AppColors.skipClr,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 20),
              _detailRow(
                Icons.category_outlined,
                "Category",
                item["category"]?.toString() ?? "Not specified",
              ),
              SizedBox(height: 12),
              _detailRow(Icons.location_on_outlined, "Location", location),
              SizedBox(height: 12),
              _detailRow(
                Icons.calendar_today_outlined,
                "Date",
                _formatDate(item["date"]),
              ),
              if (isFound) ...[
                SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: itemId.isEmpty
                        ? null
                        : () async {
                            await Navigator.push<void>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReviewClaimsScreen(item: item),
                              ),
                            );
                            if (mounted) {
                              final refreshed = await FirestoreService()
                                  .getItemById(itemId);
                              if (refreshed != null && mounted) {
                                setState(() => item = refreshed);
                              }
                            }
                          },
                    child: Text("Claims to review"),
                  ),
                ),
              ],
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _editReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryClr,
                    foregroundColor: AppColors.whiteClr,
                  ),
                  child: Text("Edit report", style: AppStyles.style16SemiBold),
                ),
              ),
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: isDeleting ? null : _deleteReport,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.errorClr,
                    side: BorderSide(color: AppColors.errorClr),
                  ),
                  child: isDeleting
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.errorClr,
                          ),
                        )
                      : Text("Delete", style: AppStyles.style16SemiBold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: AppStyles.style12Medium.copyWith(color: color)),
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primaryClr),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            "$title · $value",
            style: AppStyles.style14Medium.copyWith(
              color: AppColors.titleContainerClr,
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(Object? date) {
    DateTime? value;
    if (date is DateTime) value = date;
    if (date is Timestamp) value = date.toDate();
    if (value == null) return "Date not provided";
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
    return "${value.day} ${months[value.month - 1]} ${value.year}";
  }
}
