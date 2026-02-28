// lib/main.dart
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/stealth_calculator_screen.dart';
import 'theme.dart';
import 'config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isStealth = await Config.getStealthModeEnabled();
  runApp(MyApp(isStealth: isStealth));
}

class MyApp extends StatelessWidget {
  final bool isStealth;
  const MyApp({super.key, required this.isStealth});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SheGuard',
      debugShowCheckedModeBanner: false,
      theme: MyAppTheme.darkTheme(),
      home: isStealth ? const StealthCalculatorScreen() : const HomeScreen(),
    );
  }
}
