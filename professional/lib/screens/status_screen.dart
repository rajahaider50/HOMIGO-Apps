import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'profile_setup_screen.dart';

class StatusScreen extends StatelessWidget {
  final String status;
  final String? reason;
  const StatusScreen({super.key, required this.status, this.reason});

  @override
  Widget build(BuildContext context) {
    final cfg = switch (status) {
      'APPROVED' => (title: 'Approved', body: 'Your account is approved. You can now receive bookings.', color: AppColors.success, tint: AppColors.successTint, icon: Icons.verified_rounded),
      'REJECTED' => (title: 'Profile needs changes', body: reason?.isNotEmpty == true ? reason! : 'Admin reviewed your profile. Please update details and resubmit.', color: AppColors.error, tint: AppColors.errorTint, icon: Icons.error_outline_rounded),
      'SUSPENDED' => (title: 'Account suspended', body: reason?.isNotEmpty == true ? reason! : 'Your account is suspended. Contact Homigo support/admin for help.', color: AppColors.warning, tint: AppColors.warningTint, icon: Icons.pause_circle_outline_rounded),
      _ => (title: 'Under review', body: 'Your profile was submitted. Admin will review and approve it soon.', color: AppColors.warning, tint: AppColors.warningTint, icon: Icons.hourglass_top_rounded),
    };
    return Scaffold(
      body: SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
        const SizedBox(height: 10),
        const BrandHeader(title: 'Professional status', subtitle: 'Real admin approval controls whether you appear to patients.', image: '../shared/assets/images/doctor-female.jpg'),
        const SizedBox(height: 20),
        AppCard(child: Column(children: [
          Container(width: 72, height: 72, decoration: BoxDecoration(color: cfg.tint, shape: BoxShape.circle), child: Icon(cfg.icon, color: cfg.color, size: 36)),
          const SizedBox(height: 14),
          Text(cfg.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(cfg.body, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          StatusPill(status, fg: cfg.color, bg: cfg.tint),
          const SizedBox(height: 20),
          if (status == 'REJECTED') PrimaryBtn(label: 'Fix and resubmit profile', icon: Icons.edit_rounded, onPressed: () async {
            final snap = await SessionService().profile();
            if (!context.mounted) return;
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProfileSetupScreen(initial: snap.data() ?? {})));
          }),
          if (status == 'REJECTED') const SizedBox(height: 10),
          SecondaryBtn(label: 'Sign out', icon: Icons.logout_rounded, onPressed: () => SessionService().signOut()),
        ])),
        const Spacer(),
        const Text('Homigo Care does not provide emergency services. In danger call 1122.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
      ]))),
    );
  }
}
