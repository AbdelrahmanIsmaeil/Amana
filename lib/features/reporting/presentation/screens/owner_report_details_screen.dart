
import "dart:developer";

import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/features/reporting/data/services/report_service.dart";
import "package:amana/features/reporting/presentation/screens/report_item.dart";
import "package:amana/features/reporting/presentation/screens/review_claims_screen.dart";
import "package:dio/dio.dart";
import "package:flutter/material.dart";

class OwnerReportDetailsScreen extends StatefulWidget {
  OwnerReportDetailsScreen({super.key, required this.item});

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
      final reports = await ReportService().getMyReports();

      Map<String, dynamic>? refreshed;

      for (final report in reports) {
        if (report["id"].toString() == itemId) {
          refreshed = report;
          break;
        }
      }

      if (!mounted) return;

      if (refreshed == null) {
        Navigator.pop(context, true);
        return;
      }

      setState(() => item = refreshed!);
    } catch (error) {
      log("Refresh Report Error: $error");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Couldn't refresh report. Please try again.")),
      );
    }
  }
  String _formatDate(dynamic value) {
    if (value == null) return "Date not provided";

    final date = value is DateTime
        ? value
        : DateTime.tryParse(value.toString());

    if (date == null) return "Date not provided";

    return "${date.day}/${date.month}/${date.year}";
  }
  Future<void> _deleteReport() async {
    final confirm = await showDialog<bool>(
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
    );

    if (confirm != true || !mounted) return;

    if (itemId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Report ID is missing")),
      );
      return;
    }

    setState(() => isDeleting = true);

    log("Deleting Report ID: $itemId");

    try {
      await ReportService().deleteReport(itemId);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text("Report deleted"),
          content: Text("Your report has been permanently deleted."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text("Done"),
            ),
          ],
        ),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } on DioException catch (error) {
      log("Delete Error Status: ${error.response?.statusCode}");
      log("Delete Error Response: ${error.response?.data}");

      if (!mounted) return;

      setState(() => isDeleting = false);

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text("Couldn't delete report"),
          content: Text(
            error.response?.data is Map
                ? error.response?.data["message"]?.toString() ??
                    "Please try again."
                : "Please try again.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text("Done"),
            ),
          ],
        ),
      );
    } catch (error) {
      log("Delete Error: $error");

      if (!mounted) return;

      setState(() => isDeleting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Something went wrong. Please try again.")),
      );
    }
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
    final imageUrl = item["imageUrl"]?.toString() ?? "";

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
              imageUrl.isEmpty
                  ? Container(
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
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Image.network(
                        imageUrl,
                        height: 245,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          height: 245,
                          color: AppColors.surfaceClr,
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            size: 54,
                          ),
                        ),
                      ),
                    ),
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
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.infoClr.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isFound ? "Found" : "Lost",
                      style: AppStyles.style12Medium.copyWith(
                        color: AppColors.infoClr,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: AppStyles.style12Medium.copyWith(
                        color: statusColor,
                      ),
                    ),
                  ),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.category_outlined, size: 20, color: AppColors.primaryClr),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Category · ${item["category"]?.toString() ?? "Not specified"}",
                      style: AppStyles.style14Medium.copyWith(
                        color: AppColors.titleContainerClr,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on_outlined, size: 20, color: AppColors.primaryClr),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Location · $location",
                      style: AppStyles.style14Medium.copyWith(
                        color: AppColors.titleContainerClr,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.primaryClr),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                        "Date · ${_formatDate(item["date"])}",
                        style: AppStyles.style14Medium.copyWith(
                          color: AppColors.titleContainerClr,
                        ),
                      ),
                  ),
                ],
              ),Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: AppColors.primaryClr,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Date · ${_formatDate(item["date"])}",
                      style: AppStyles.style14Medium.copyWith(
                        color: AppColors.titleContainerClr,
                      ),
                    ),
                  ),
                ],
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
                  onPressed: isDeleting ? null : _editReport,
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
}