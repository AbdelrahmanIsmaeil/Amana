import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/core/utils/validators.dart';
import 'package:amana/core/widgets/custom_text_field.dart';
import 'package:amana/features/authentication/presentation/screens/sign_up_screen.dart';
import 'package:amana/features/authentication/presentation/widgets/login_header_section.dart';
import 'package:amana/features/authentication/presentation/widgets/login_social_section.dart';
import 'package:amana/features/authentication/presentation/widgets/or_divider.dart';
import 'package:amana/features/navigation/presentation/screens/main_screen.dart';
import 'package:amana/features/onboarding/presentation/widgets/custom_elevated_button.dart';
import 'package:amana/features/onboarding/presentation/widgets/custom_text_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isVisiable = true;
  bool isLoading = false;
  bool rememberMe = false;
  final GlobalKey<FormState> myKey = GlobalKey();
  final TextEditingController emailCtl = TextEditingController();
  final TextEditingController passwordCtl = TextEditingController();

  @override
  void dispose() {
    super.dispose();
    emailCtl.dispose();
    passwordCtl.dispose();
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
                  LoginHeaderSection(
                    logo: "assets/images/logo.png",
                    title: "Welcome Back",
                    subTitle: " Your next happy reunion is waiting",
                  ),
                  SizedBox(height: 32),
                  CustomTextField(
                    prefixIcon: Icon(Icons.mail_outline),
                    controller: emailCtl,
                    title: 'Email Address',
                    hintText: 'Enter your email',
                    validator: (email) {
                      return Validator.validateEmail(email!);
                    },
                  ),
                  SizedBox(height: 16),
                  CustomTextField(
                    prefixIcon: Icon(Icons.lock_outline),
                    controller: passwordCtl,
                    title: 'Password',
                    hintText: 'Please enter your password',
                    obscureText: isVisiable,
                    validator: (password) {
                      return Validator.validatePassword(password!);
                    },
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          isVisiable = !isVisiable;
                        });
                      },
                      icon: Icon(
                        isVisiable ? Icons.visibility_off : Icons.visibility,
                        color: AppColors.skipClr,
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: rememberMe,
                        activeColor: AppColors.primaryClr,
                        onChanged: (value) {
                          setState(() {
                            rememberMe = value!;
                          });
                        },
                      ),
                      Text(
                        'Remember Me',
                        style: AppStyles.style16Bold
                      ),
                      Spacer(),
                      CustomTextButton(
                        text: 'Forgot Password?',
                        textClr: AppColors.primaryClr,
                        onPressed: () {},
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : CustomElevatedButton(
                          text: 'Login',
                          onPressed: () async {
                            if (myKey.currentState!.validate()) {
                              setState(() => isLoading = true);
                              try {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => MainScreen()));
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Login failed. Please try again.',
                                    ),
                                  ),
                                );
                              } finally {
                                setState(() => isLoading = false);
                              }
                            }
                          },
                      ),
                  SizedBox(height: 15),
                  OrDivider(),
                  SizedBox(height: 15),
                  LoginSocialSection(),
                  SizedBox(height: 70),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset("assets/icons/trust_shield.svg"),
                      Text(
                        "  Your details stay in safe hands ",
                        style: AppStyles.style14SemiBold.copyWith(
                          color: AppColors.skipClr,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "New to Amana? ",
                        style: AppStyles.style16SemiBold.copyWith(
                          color: AppColors.skipClr,
                        ),
                      ),
                      CustomTextButton(
                        text: 'Create an account',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SignUpScreen(),
                            ),
                          );
                        },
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