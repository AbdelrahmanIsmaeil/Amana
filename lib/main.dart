import 'package:flutter/material.dart';
import 'package:amana/screens/item_details_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: ItemDetailsScreen (
        body: Center(
          child: Text('Hello Amana', style: TextStyle(fontSize: 32)),
        ),
      ),
    );
  }
}