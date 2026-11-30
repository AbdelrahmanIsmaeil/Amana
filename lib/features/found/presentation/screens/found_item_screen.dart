import 'package:flutter/material.dart';

class FoundItemScreen extends StatelessWidget {
  const FoundItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Text("Found Item Screen"),
        ),
      ),
    );
  }
}