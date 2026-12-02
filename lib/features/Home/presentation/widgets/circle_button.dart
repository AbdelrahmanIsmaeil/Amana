import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.assetName,
    required this.title,
    required this.subtitle,
    required this.textColor,
    required this.iconColor,
    required this.color,
    required this.onTap,
  });

  final String assetName;
  final String title;
  final String subtitle;
  final Color textColor;
  final Color iconColor;
  final Color color;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipOval(
        child: Container(
          width: 165,
          height: 165,
          color: color,
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(assetName, width: 50, height: 50,),
                    SizedBox(height: 4),
                    Text(title,style: AppStyles.style24ExtraBold.copyWith(color: textColor)),
                    Text(subtitle,style: AppStyles.style16SemiBold.copyWith(color: textColor)),
                  ],
                ),
              ),
              Positioned(
                child: Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/noise.png'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}