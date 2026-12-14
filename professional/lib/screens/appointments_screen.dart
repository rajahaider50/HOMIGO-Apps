import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class ProAppointmentsScreen extends StatelessWidget {
  const ProAppointmentsScreen({super.key});

  Future<void> _setStatus(BuildContext context, String id, String status) async {
    final reasonCtrl = TextEditingController();
    final needsReason = status == 'DECLINED' || status == 'CANCELLED';
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: Text(status == 'CONFIRMED' ? 'Accept appointment?' : status == 'DECLINED' ? 'Decline appointment' : 'Update appointment'),
      content: needsReason ? TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason'), maxLines: 3) : Text('Mark this appointment as $status?'),
      actions: [TextButton(onPressed: ()=>Navigator.pop(context,false), child: const Text('Back')), FilledButton(onPressed: ()=>Navigator.pop(context,true), child: const Text('Confirm'))],
    ));
    if (ok != true) return;
    await FirebaseFirestore.instance.collection('appointments').doc(id).set({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
      if (needsReason) 'cancelReason': reasonCtrl.text.trim(),
      'statusHistory': FieldValue.arrayUnion([{'status': status, 'at': DateTime.now().millisecondsSinceEpoch, 'by': SessionService().user?.uid ?? 'professional', if (needsReason) 'reason': reasonCtrl.text.trim()}]),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    final uid = SessionService().user?.uid;
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      Text('Appointments', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 6),
      const Text('Accept, decline, or complete real patient bookings.'),
      const SizedBox(height: 16),
      if (uid == null) const Text('Not signed in') else StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('appointments').where('professionalId', isEqualTo: uid).snapshots(),
        builder: (context, snap) {
          final docs = [...(snap.data?.docs ?? [])];
          docs.sort((a,b)=>((b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0).compareTo((a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0));
          if (docs.isEmpty) return const AppCard(child: EmptyState(title: 'No bookings yet', body: 'Your real bookings will appear here.', image: '../shared/assets/images/nurse-care.jpg'));
          return Column(children: docs.map((d) {
            final m = d.data(); final status = (m['status'] ?? 'PENDING').toString();
            final color = status=='CONFIRMED'?AppColors.success:status=='PENDING'?AppColors.warning:status=='COMPLETED'?AppColors.primary:AppColors.error;
            return Padding(padding: const EdgeInsets.only(bottom: 12), child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
              Row(children:[Expanded(child: Text((m['patientName'] ?? 'Patient').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.ink))), StatusPill(status, fg: color, bg: color.withOpacity(.1))]),
              const SizedBox(height: 8),
              Text('Date: ${m['date'] ?? '-'}   Time: ${m['slotTime'] ?? m['time'] ?? '-'}'),
              Text('Area: ${m['address'] ?? m['city'] ?? '-'}'),
              if ((m['notes'] ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top:6), child: Text('Notes: ${m['notes']}')),
              const SizedBox(height: 12),
              if (status == 'PENDING') Row(children:[
                Expanded(child: PrimaryBtn(label: 'Accept', onPressed: ()=>_setStatus(context, d.id, 'CONFIRMED'))),
                const SizedBox(width: 10),
                Expanded(child: OutlinedButton(onPressed: ()=>_setStatus(context, d.id, 'DECLINED'), child: const Text('Decline'))),
              ]),
              if (status == 'CONFIRMED') PrimaryBtn(label: 'Mark completed', onPressed: ()=>_setStatus(context, d.id, 'COMPLETED')),
            ])));
          }).toList());
        },
      ),
    ]));
  }
}
