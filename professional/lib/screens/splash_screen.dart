import 'dart:async';
import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import 'auth_gate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..forward();
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1700), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, a, __) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Curves.easeOut), child: const AuthGate()),
      ));
    });
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFF6FAFB), Color(0xFFE8F6F7)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: Center(child: AnimatedBuilder(animation: _c, builder: (_, __) {
          final t = Curves.easeOutCubic.transform(_c.value);
          return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, (1-t)*20), child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32), boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(.08), blurRadius: 40, offset: const Offset(0, 16))]),
              child: Image.asset('../shared/assets/brand/logo-stacked-transparent.png', width: 130, height: 130)),
            const SizedBox(height: 24),
            const Text('HOMIGO', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: AppColors.primary, letterSpacing: 1.2)),
            const SizedBox(height: 6),
            const Text('Because Care Begins at Home', style: TextStyle(color: AppColors.slate, fontSize: 14)),
            const SizedBox(height: 28),
            const SizedBox(width: 120, child: ClipRRect(borderRadius: BorderRadius.all(Radius.circular(99)), child: LinearProgressIndicator(minHeight: 4, backgroundColor: Color(0xFFDCEBEC), color: AppColors.aqua))),
          ])));
        })),
      ),
    );
  }
}
