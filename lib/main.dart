import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import "package:firebase_core/firebase_core.dart";
import "firebase_options.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const Amana());
}

class Amana extends StatelessWidget {
  const Amana({super.key});

  // This widget is the root of your application
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.scaffoldClr,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.scaffoldClr,
        )
      ),
      home: SplashScreen(),
    );
  }
}
