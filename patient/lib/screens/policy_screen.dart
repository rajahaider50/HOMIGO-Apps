import 'package:flutter/material.dart';
import '../widgets/ui.dart';

class PolicyScreen extends StatelessWidget {
  final String title;
  final String body;
  const PolicyScreen({super.key, required this.title, required this.body});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(title)), body: ListView(padding: const EdgeInsets.all(20), children:[AppCard(child: Text(body, style: const TextStyle(height: 1.5)))]));
  }
}

class AppPolicies {
  static const privacy = 'Homigo Care collects your name, phone number, city, and health-booking details only to provide home healthcare services. Documents (CNIC/license) are used for verification. We do not sell personal data. For account deletion or data requests, contact Homigo Care support.';
  static const terms = 'Homigo Care connects patients with verified healthcare professionals. It is not an emergency service. For emergencies call local emergency services immediately. Users must provide accurate information. Professionals are responsible for their credentials and service quality. Admin may approve, reject, or suspend accounts for safety and compliance.';
}
