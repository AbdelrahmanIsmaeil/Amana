import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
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

  void showClaimSheet() {
    detailsController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: detailsController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "Write details to prove ownership",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: detailsController.text.trim().isEmpty
                    ? null
                    : () {
                        final message = detailsController.text.trim();
                        Navigator.pop(context);
                        debugPrint("Claim message: $message");
                      },
                child: Text("Send claim"),
              ),
            ],
          ),
        );
      },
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
        child: Text(
          "This might be mine",
          style: AppStyles.style16Bold,
        ),
      ),
    );
  }
}