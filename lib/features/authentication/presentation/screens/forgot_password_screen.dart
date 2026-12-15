import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/core/utils/validators.dart";
import "package:amana/core/widgets/custom_text_field.dart";
import "package:amana/features/onboarding/presentation/widgets/custom_elevated_button.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> myKey = GlobalKey();
  final TextEditingController emailCtl = TextEditingController();

  bool isLoading = false, isSent = false;

  @override
  void dispose() {
    emailCtl.dispose();
    super.dispose();
  }

    Future<void> sendResetLink() async {
      if (!myKey.currentState!.validate()) return;
      setState(() => isLoading = true);

      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: emailCtl.text.trim());
        if (!mounted) return;
        setState(() { isSent = true; isLoading = false; });
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? "Something went wrong")),
        );
      } catch (e) {
        if (!mounted) return;
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please try again")),
        );
      }
    }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: BoxDecoration(
        color: AppColors.whiteClr,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 65, height: 5,
                  decoration: BoxDecoration(color: AppColors.indicatorClr, borderRadius: BorderRadius.circular(10)),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: AppColors.titleContainerClr, size: 28),
                ),
              ),
              if (isSent)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 25),
                    Text("Reset link sent", style: AppStyles.style28ExtraBold.copyWith(color: AppColors.titleContainerClr)),
                    SizedBox(height: 20),
                    Text(
                      "Check your inbox for a secure link to reset your password.",
                      style: AppStyles.style18SemiBold.copyWith(color: AppColors.skipClr, fontWeight: FontWeight.w400),
                    ),
                    SizedBox(height: 55),
                    CustomElevatedButton(text: "Done", onPressed: () => Navigator.pop(context)),
                    SizedBox(height: 10),
                  ],
                )
              else
                Form(
                  key: myKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Forgot Password?", style: AppStyles.style28ExtraBold.copyWith(color: AppColors.titleContainerClr)),
                      SizedBox(height: 12),
                      Text(
                        "Enter your email address below and we'll send you a secure link to reset your password.",
                        style: AppStyles.style18SemiBold.copyWith(color: AppColors.skipClr, fontWeight: FontWeight.w400),
                      ),
                      SizedBox(height: 32),
                      CustomTextField(
                        title: "Email address",
                        hintText: "Enter your email",
                        controller: emailCtl,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icon(Icons.mail_outline),
                        validator: (email) => Validator.validateEmail(email ?? ""),
                      ),
                      SizedBox(height: 36),
                      isLoading
                          ? Center(child: CircularProgressIndicator())
                          : CustomElevatedButton(text: "Send reset link", onPressed: sendResetLink),
                      SizedBox(height: 24),
                      Center(
                        child: Text("Check your inbox and spam folder", style: AppStyles.style14Regular.copyWith(color: AppColors.skipClr)),
                      ),
                      SizedBox(height: 35),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}