import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/features/authentication/data/services/firestore_service.dart";
import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";

class ClaimButton extends StatefulWidget {
  const ClaimButton({super.key, required this.item});

  final Map<String, dynamic> item;

  @override
  State<ClaimButton> createState() => _ClaimButtonState();
}

class _ClaimButtonState extends State<ClaimButton> {
  final TextEditingController detailsController = TextEditingController();

  @override
  void dispose() {
    detailsController.dispose();
    super.dispose();
  }

  Future<void> showClaimSheet() async {
    detailsController.clear();

    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        var isSubmitting = false;
        var showDetailsError = false;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.whiteClr,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(24, 12, 24, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 44,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.indicatorClr,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: Icon(
                              Icons.close,
                              color: AppColors.titleContainerClr,
                            ),
                          ),
                        ),
                        Text(
                          "Is this your ${widget.item["title"]?.toString().trim().isNotEmpty == true ? widget.item["title"] : "item"}?",
                          style: AppStyles.style24Bold.copyWith(
                            color: AppColors.titleContainerClr,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Share a detail only the owner would know. Your answer is only visible to the finder.",
                          style: AppStyles.style14Regular.copyWith(
                            color: AppColors.skipClr,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 22),
                        TextField(
                          controller: detailsController,
                          minLines: 4,
                          maxLines: 4,
                          maxLength: 500,
                          onChanged: (_) => setSheetState(() {
                            showDetailsError = false;
                          }),
                          decoration: InputDecoration(
                            labelText: "What makes it yours?",
                            hintText: "Share a specific detail...",
                            alignLabelWithHint: true,
                            filled: true,
                            fillColor: AppColors.backgroundClr,
                            contentPadding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.indicatorClr,
                              ),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.infoClr,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                        if (showDetailsError)
                          Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text(
                              "Please share one detail so the finder can verify your claim.",
                              style: AppStyles.style12Medium.copyWith(
                                color: AppColors.errorClr,
                              ),
                            ),
                          ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: AppColors.titleContainerClr,
                              size: 22,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "Never share ID numbers or payment details.",
                                style: AppStyles.style12Medium.copyWith(
                                  color: AppColors.skipClr,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    final message = detailsController.text
                                        .trim();
                                    if (message.isEmpty) {
                                      setSheetState(
                                        () => showDetailsError = true,
                                      );
                                      return;
                                    }
                                    final itemId = widget.item["id"]
                                        ?.toString();

                                    if (itemId == null || itemId.isEmpty) {
                                      ScaffoldMessenger.of(sheetContext)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "Unable to send a claim for this item.",
                                              ),
                                            ),
                                          );
                                      return;
                                    }

                                    setSheetState(() => isSubmitting = true);

                                    try {
                                      await FirestoreService().createClaim(
                                        itemId: itemId,
                                        details: message,
                                      );

                                      if (!sheetContext.mounted) return;
                                      Navigator.pop(sheetContext, true);
                                    } on FirebaseException catch (error) {
                                      if (!sheetContext.mounted) return;

                                      setSheetState(() => isSubmitting = false);

                                      ScaffoldMessenger.of(sheetContext)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                error.message ??
                                                    "Failed to send claim.",
                                              ),
                                            ),
                                          );
                                    } catch (error) {
                                      if (!sheetContext.mounted) return;

                                      setSheetState(() => isSubmitting = false);

                                      ScaffoldMessenger.of(sheetContext)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "Could not send claim: $error",
                                              ),
                                            ),
                                          );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryClr,
                              disabledBackgroundColor:
                                  AppColors.primaryLightClr,
                              foregroundColor: AppColors.whiteClr,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 8,
                              shadowColor: AppColors.primaryLightClr,
                            ),
                            child: isSubmitting
                                ? SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.whiteClr,
                                    ),
                                  )
                                : Text(
                                    "Send claim",
                                    style: AppStyles.style16SemiBold,
                                  ),
                          ),
                        ),
                        SizedBox(height: 14),
                        Center(
                          child: Text(
                            "The finder will review your request.",
                            style: AppStyles.style12Medium.copyWith(
                              color: AppColors.skipClr,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (submitted != true || !mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(36)),
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Claim sent",
                style: AppStyles.style24Bold.copyWith(
                  color: AppColors.titleContainerClr,
                ),
              ),
              SizedBox(height: 18),
              Text(
                "The finder will review your ownership detail.\n"
                "I’ll keep you updated in My claims.",
                style: AppStyles.style16SemiBold.copyWith(
                  color: AppColors.skipClr,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryClr,
                    foregroundColor: AppColors.whiteClr,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                    elevation: 8,
                    shadowColor: AppColors.primaryLightClr,
                  ),
                  child: Text("Done", style: AppStyles.style16SemiBold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: showClaimSheet,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryClr,
          foregroundColor: AppColors.whiteClr,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text("This might be mine", style: AppStyles.style16Bold),
      ),
    );
  }
}
