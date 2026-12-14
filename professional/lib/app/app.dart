import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../screens/splash_screen.dart';

class HomigoProfessionalApp extends StatelessWidget {
  const HomigoProfessionalApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homigo Professional',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashScreen(),
    );
  }
}
