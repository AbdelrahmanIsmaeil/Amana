import 'dart:async';

import 'package:amana/features/onboarding/presentation/screens/onboarding_screens.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
    void initState() {
      super.initState();
      Timer(Duration(seconds: 1), () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => OnboardingScreens()));
      });
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Image.asset("assets/images/logo.png", width: 250),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 20),
              child: Text("Lost it? It is in safe hands",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}