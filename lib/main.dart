import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const Amana());
}

class Amana extends StatelessWidget {
  const Amana({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.scaffoldClr,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.scaffoldClr,
        ),
      ),
      home: SplashScreen(),
    );
  }
}