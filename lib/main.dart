import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/screens/splash_screen.dart';

void main() {
  runApp(const RecartMart());
}

class RecartMart extends StatelessWidget {
  const RecartMart({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}