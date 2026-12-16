import "dart:developer";

import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/core/utils/validators.dart";
import "package:amana/core/widgets/custom_text_field.dart";
import "package:amana/features/authentication/data/services/firestore_service.dart";
import "package:amana/features/authentication/presentation/screens/forgot_password_screen.dart";
import "package:amana/features/authentication/presentation/screens/sign_up_screen.dart";
import "package:amana/features/authentication/presentation/widgets/login_header_section.dart";
import "package:amana/features/authentication/presentation/widgets/login_social_section.dart";
import "package:amana/features/authentication/presentation/widgets/or_divider.dart";
import "package:amana/features/authentication/data/services/firebase_auth_service.dart";
import "package:amana/features/navigation/presentation/screens/main_screen.dart";
import "package:amana/features/onboarding/presentation/widgets/custom_elevated_button.dart";
import "package:amana/features/onboarding/presentation/widgets/custom_text_button.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:flutter_svg/svg.dart";

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuthService authService = FirebaseAuthService();
  bool isVisiable = true, isLoading = false, rememberMe = false;
  final GlobalKey<FormState> myKey = GlobalKey();
  final TextEditingController emailCtl = TextEditingController(), passwordCtl = TextEditingController();

  @override
  void dispose() {
    emailCtl.dispose();
    passwordCtl.dispose();
    super.dispose();
  }

  Future<void> signInWithGoogle() async {
    setState(() => isLoading = true);
    try {
      final credential = await authService.signInWithGoogle();
      final user = credential.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: "google-sign-in-failed",
          message: "Google sign-in did not return a user.",
        );
      }

      await FirestoreService().saveUserIfNotExists(user);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainScreen()),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? "Google sign-in failed.")),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Form(
              key: myKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LoginHeaderSection(logo: "assets/images/logo.png", title: "Welcome Back", subTitle: "Your next happy reunion is waiting"),
                  SizedBox(height: 32),
                  CustomTextField(
                    prefixIcon: Icon(Icons.mail_outline),
                    controller: emailCtl,
                    title: "Email Address",
                    hintText: "Enter your email",
                    validator: (email) => Validator.validateEmail(email!),
                  ),
                  SizedBox(height: 16),
                  CustomTextField(
                    prefixIcon: Icon(Icons.lock_outline),
                    controller: passwordCtl,
                    title: "Password",
                    hintText: "Please enter your password",
                    obscureText: isVisiable,
                    validator: (password) => Validator.validatePassword(password!),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => isVisiable = !isVisiable),
                      icon: Icon(isVisiable ? Icons.visibility_off : Icons.visibility, color: AppColors.skipClr),
                    ),
                  ),
                  SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: CustomTextButton(
                      text: "Forgot Password?",
                      textClr: AppColors.primaryClr,
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => ForgotPasswordScreen(),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  isLoading
                      ? Center(child: CircularProgressIndicator())
                      : CustomElevatedButton(
                          text: "Login",
                          onPressed: () async {
                          if (!myKey.currentState!.validate()) return;
                            setState(() => isLoading = true);
                            try {
                              await authService.login(emailCtl.text.trim(), passwordCtl.text.trim());
                              final user = FirebaseAuth.instance.currentUser!;
                              if (!user.emailVerified) {
                                await user.sendEmailVerification();
                                await FirestoreService().saveUserIfNotExists(user);
                                await authService.logout();
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Verification email sent. Please check your inbox.")),
                                );
                                return;
                              }
                              await FirestoreService().saveUserIfNotExists(user);
                              log("User UID: ${user.uid}");
                              log("Firestore save completed");
                              if (!mounted) return;
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => MainScreen()),
                              );
                            } on FirebaseAuthException catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.message ?? "Login failed")),
                              );
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            } finally {
                              if (mounted) setState(() => isLoading = false);
                            }
                          },
                        ),
                  SizedBox(height: 15),
                  OrDivider(),
                  SizedBox(height: 15),
                  LoginSocialSection(
                    onGooglePressed: isLoading ? null : signInWithGoogle,
                    onFacebookPressed: isLoading
                        ? null
                        : () => ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Facebook sign-in is not configured yet.",
                              ),
                            ),
                          ),
                  ),
                  SizedBox(height: 70),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset("assets/icons/trust_shield.svg"),
                      Text("  Your details stay in safe hands ", style: AppStyles.style14SemiBold.copyWith(color: AppColors.skipClr)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("New to Amana? ", style: AppStyles.style16SemiBold.copyWith(color: AppColors.skipClr)),
                      CustomTextButton(
                        text: "Create an account",
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SignUpScreen())),
                        textClr: AppColors.primaryClr,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
