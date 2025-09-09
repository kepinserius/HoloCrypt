import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const HoloCryptApp());
}

class HoloCryptApp extends StatelessWidget {
  const HoloCryptApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HoloCrypt',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}