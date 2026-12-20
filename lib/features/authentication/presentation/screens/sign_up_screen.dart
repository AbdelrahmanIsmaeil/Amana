

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/core/utils/validators.dart';
import 'package:amana/core/widgets/custom_text_field.dart';
import 'package:amana/features/authentication/data/services/firestore_service.dart';
import 'package:amana/features/authentication/presentation/screens/login_screen.dart';
import 'package:amana/features/authentication/presentation/widgets/custom_password_field.dart';
import 'package:amana/features/authentication/presentation/widgets/login_social_section.dart';
import 'package:amana/features/authentication/presentation/widgets/or_divider.dart';
import 'package:amana/features/authentication/presentation/widgets/sign_up_header.dart';
import 'package:amana/features/authentication/data/services/firebase_auth_service.dart';
import 'package:amana/features/onboarding/presentation/widgets/custom_elevated_button.dart';
import 'package:amana/features/onboarding/presentation/widgets/custom_text_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final FirebaseAuthService authService = FirebaseAuthService();
  final GlobalKey<FormState> myKey = GlobalKey();
  final TextEditingController firstNameCtl = TextEditingController();
  final TextEditingController lastNameCtl = TextEditingController();
  final TextEditingController emailCtl = TextEditingController();
  final TextEditingController passwordCtl = TextEditingController();
  final TextEditingController confirmPasswordCtl = TextEditingController();
  bool isVisiablePassword = true;
  bool isVisiableConfirmPassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    super.dispose();
    emailCtl.dispose();
    passwordCtl.dispose();
    confirmPasswordCtl.dispose();
    firstNameCtl.dispose();
    lastNameCtl.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundClr,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Form(
              key: myKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SignUpHeader(title: "A little trust starts here", subTitle: " Join a community that cares"),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          prefixIcon: Icon(Icons.person_2_outlined),
                          controller: firstNameCtl,
                          title: 'First Name',
                          hintText: 'Your first name',
                          validator: (firstName) {
                            return Validator.validateUserName(firstName!);
                          },
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          prefixIcon: Icon(Icons.person_2_outlined),
                          controller: lastNameCtl,
                          title: 'Last Name',
                          hintText: 'Your last name',
                          validator: (lastName) {
                            return Validator.validateUserName(lastName!);
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  CustomTextField(
                    prefixIcon: Icon(Icons.mail_outline),
                    controller: emailCtl,
                    title: 'Email Address',
                    hintText: 'Enter your email',
                    validator: (email) {
                      return Validator.validateEmail(email!);
                    },
                  ),
                  SizedBox(height: 12),
                  CustomPasswordField(
                    controller: passwordCtl,
                    title: 'Password',
                    hintText: 'Please enter your password',
                    validator: (password) {
                      return Validator.validatePassword(password!);
                    },
                    obscureText: isVisiablePassword,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          isVisiablePassword = !isVisiablePassword;
                        });
                      },
                      icon: Icon(
                        isVisiablePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppColors.skipClr,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  CustomPasswordField(
                    controller: confirmPasswordCtl,
                    title: 'Confirm Password',
                    hintText: 'Confirm your password',
                    obscureText: isVisiableConfirmPassword,
                    validator: (confirmPassword) {
                      return Validator.validateConfirmPassword(
                        passwordCtl.text,
                        confirmPassword!,
                      );
                    },
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          isVisiableConfirmPassword =
                              !isVisiableConfirmPassword;
                        });
                      },
                      icon: Icon(
                        isVisiableConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppColors.skipClr,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),

                  FormField<bool>(
                    initialValue: false,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) => value == true
                        ? null
                        : 'You must agree to the Terms of Service and Privacy Policy.',
                    builder: (field) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              visualDensity: VisualDensity(
                                horizontal: -4,
                                vertical: -2,
                              ),
                              activeColor: AppColors.primaryClr,
                              value: field.value ?? false,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              onChanged: field.didChange,
                            ),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'I agree to the ',
                                      style: AppStyles.style14Regular.copyWith(
                                        color: AppColors.skipClr,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Terms of Service',
                                      style: AppStyles.style14Bold.copyWith(
                                        color: AppColors.primaryClr,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' & ',
                                      style: AppStyles.style14Regular.copyWith(
                                        color: AppColors.skipClr,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Privacy Policy',
                                      style: AppStyles.style14Bold.copyWith(
                                        color: AppColors.primaryClr,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (field.hasError)
                          Padding(
                            padding: EdgeInsets.only(left: 12),
                            child: Text(
                              field.errorText!,
                              style: TextStyle(
                                color: AppColors.errorClr,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  isLoading
                ? const Center(child: CircularProgressIndicator())
                : CustomElevatedButton(
                    text: 'Create Account',
                    onPressed: () async {
                      if (myKey.currentState!.validate()) {
                        setState(() => isLoading = true);
                        try {
                        await authService.register(emailCtl.text.trim(), passwordCtl.text.trim());
                        await authService.sendEmailVerification();
                        await FirestoreService().createUser(
                          uid: FirebaseAuth.instance.currentUser!.uid,
                          firstName: firstNameCtl.text.trim(),
                          lastName: lastNameCtl.text.trim(),
                          email: emailCtl.text.trim(),
                        );
                        await FirebaseAuth.instance.currentUser!.updateDisplayName(
                          "${firstNameCtl.text.trim()} ${lastNameCtl.text.trim()}",
                        );
                        await FirebaseAuth.instance.currentUser!.reload();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Verification email sent Please check your inbox")),
                        );
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen()));
                      } on FirebaseAuthException catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.message ?? "Registration failed")),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Something went wrong")),
                        );
                      } finally {
                        if (mounted) setState(() => isLoading = false);
                      }
                      }
                    },
                  ),
                  SizedBox(height: 8),
                  OrDivider(),
                  SizedBox(height: 10),
                  LoginSocialSection(
                    onGooglePressed: (){},
                    onFacebookPressed: (){}
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account?",
                        style: AppStyles.style14SemiBold.copyWith(
                          color: AppColors.skipClr,
                        ),
                      ),
                      CustomTextButton(
                        text: 'Login',
                        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen(),)),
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