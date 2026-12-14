import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = SessionService();
    final uid = session.user?.uid;
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: session.profileStream(),
        builder: (context, snap) {
          final name = (snap.data?.data()?['fullName'] ?? 'Professional').toString();
          return BrandHeader(title: 'Assalam-o-Alaikum, $name', subtitle: 'Manage bookings, availability, and your professional profile.', image: '../shared/assets/images/doctor-male.jpg');
        },
      ),
      const SizedBox(height: 18),
      if (uid == null) const Text('Not signed in') else StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('appointments').where('professionalId', isEqualTo: uid).snapshots(),
        builder: (context, snap) {
          final docs = snap.data?.docs ?? [];
          int pending=0, confirmed=0, completed=0, today=0;
          final now = DateTime.now();
          final todayStr = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
          for (final d in docs) {
            final m = d.data();
            final s = (m['status'] ?? '').toString();
            if (s == 'PENDING') pending++;
            if (s == 'CONFIRMED') confirmed++;
            if (s == 'COMPLETED') completed++;
            if ((m['date'] ?? '') == todayStr && (s == 'PENDING' || s == 'CONFIRMED')) today++;
          }
          Widget stat(String label, String value, IconData icon, Color color) => Expanded(child: AppCard(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
            Icon(icon, color: color), const SizedBox(height: 10), Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.ink)), const SizedBox(height: 4), Text(label),
          ])));
          return Column(children: [
            Row(children: [stat('Pending', '$pending', Icons.hourglass_bottom_rounded, AppColors.warning), const SizedBox(width: 12), stat('Today', '$today', Icons.today_rounded, AppColors.primary)]),
            const SizedBox(height: 12),
            Row(children: [stat('Confirmed', '$confirmed', Icons.check_circle_rounded, AppColors.success), const SizedBox(width: 12), stat('Completed', '$completed', Icons.task_alt_rounded, AppColors.aqua)]),
          ]);
        },
      ),
      const SizedBox(height: 18),
      Text('Recent appointments', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      if (uid != null) StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('appointments').where('professionalId', isEqualTo: uid).limit(20).snapshots(),
        builder: (context, snap) {
          final docs = [...(snap.data?.docs ?? [])];
          docs.sort((a,b)=>((b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0).compareTo((a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0));
          if (docs.isEmpty) return const AppCard(child: EmptyState(title: 'No appointments yet', body: 'When patients book you, requests will appear here in real time.', image: '../shared/assets/images/home-visit.jpg'));
          return Column(children: docs.take(5).map((d) {
            final m = d.data();
            final status = (m['status'] ?? 'PENDING').toString();
            final color = status=='CONFIRMED'?AppColors.success:status=='PENDING'?AppColors.warning:status=='COMPLETED'?AppColors.primary:AppColors.error;
            return Padding(padding: const EdgeInsets.only(bottom: 10), child: AppCard(child: Row(children:[
              Container(width: 46, height: 46, decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.person_rounded, color: color)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text((m['patientName'] ?? 'Patient').toString(), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)), const SizedBox(height: 4), Text('${m['date'] ?? ''} • ${m['slotTime'] ?? m['time'] ?? ''}')])),
              StatusPill(status, fg: color, bg: color.withOpacity(.1)),
            ])));
          }).toList());
        },
      ),
    ]));
  }
}
