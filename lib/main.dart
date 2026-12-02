import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:amana/screens/item_details_screen.dart';

void main() {
  runApp(const Amana());
}

class Amana extends StatelessWidget {
  const Amana({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: ItemDetailsScreen(
        body: Center(
          child: Text('Hello Amana', style: TextStyle(fontSize: 32)),
        ),
      ),
      home: SplashScreen(),
    );
  }
}
