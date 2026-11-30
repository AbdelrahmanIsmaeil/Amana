import 'package:flutter/material.dart';

class LostItemScreen extends StatelessWidget {
  const LostItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Text("Lost Item Screen"),
        ),
      ),
    );
  }
}