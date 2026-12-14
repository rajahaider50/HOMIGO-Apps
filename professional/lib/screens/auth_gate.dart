import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/session.dart';
import 'login_screen.dart';
import 'profile_setup_screen.dart';
import 'status_screen.dart';
import 'shell_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final session = SessionService();
    return StreamBuilder(
      stream: session.authChanges(),
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!authSnap.hasData) return const LoginScreen();
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: session.profileStream(),
          builder: (context, snap) {
            if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
            final data = snap.data?.data() ?? {};
            final complete = data['profileComplete'] == true;
            final status = (data['status'] ?? 'PENDING').toString();
            if (!complete) return ProfileSetupScreen(initial: data);
            if (status != 'APPROVED') return StatusScreen(status: status, reason: data['rejectionReason']?.toString());
            return const ProShell();
          },
        );
      },
    );
  }
}
