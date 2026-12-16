import 'package:amana/features/authentication/presentation/widgets/custom_social_button.dart';
import 'package:flutter/material.dart';

class LoginSocialSection extends StatelessWidget {
  const LoginSocialSection({
    super.key,
    required this.onGooglePressed,
    required this.onFacebookPressed,
  });

  final VoidCallback? onGooglePressed;
  final VoidCallback? onFacebookPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 20,
      children: [
        Expanded(
          child: CustomSocialButton(
            text: 'Google',
            iconPath: 'assets/images/250px-Google_Favicon_2025.svg.png',
            onPressed: onGooglePressed,
          ),
        ),
        Expanded(
          child: CustomSocialButton(
            text: 'Facebook',
            iconPath: 'assets/images/250px-2023_Facebook_icon.svg.png',
            onPressed: onFacebookPressed,
          ),
        ),
      ],
    );
  }
}