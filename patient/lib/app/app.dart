import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../screens/splash_screen.dart';

class HomigoPatientApp extends StatelessWidget {
  const HomigoPatientApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homigo Patient',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashScreen(),
    );
  }
}
