import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class PatientAppointmentsScreen extends StatelessWidget {
  const PatientAppointmentsScreen({super.key});

  Future<void> _cancel(BuildContext context, String id, String? proId, String? date, String? slot) async {
    final reason = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (_)=>AlertDialog(title: const Text('Cancel appointment?'), content: TextField(controller: reason, decoration: const InputDecoration(labelText:'Reason (optional)')), actions:[TextButton(onPressed: ()=>Navigator.pop(context,false), child: const Text('Back')), FilledButton(onPressed: ()=>Navigator.pop(context,true), child: const Text('Cancel appointment'))]));
    if (ok != true) return;
    final db = FirebaseFirestore.instance;
    await db.collection('appointments').doc(id).set({
      'status':'CANCELLED','cancelReason':reason.text.trim(),'updatedAt':FieldValue.serverTimestamp(),
      'statusHistory': FieldValue.arrayUnion([{'status':'CANCELLED','at':DateTime.now().millisecondsSinceEpoch,'by':SessionService().user?.uid,'reason':reason.text.trim()}]),
    }, SetOptions(merge:true));
    if (proId != null && date != null && slot != null) {
      final lockId='${proId}_${date}_${slot.replaceAll(':','')}';
      await db.collection('slotLocks').doc(lockId).delete().catchError((_){});
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = SessionService().user?.uid;
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      Text('Appointments', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 6),
      const Text('Track your real booking requests and status updates.'),
      const SizedBox(height: 16),
      if (uid == null) const Text('Not signed in') else StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('appointments').where('patientId', isEqualTo: uid).snapshots(),
        builder: (context, snap) {
          final docs = [...(snap.data?.docs ?? [])];
          docs.sort((a,b)=>((b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0).compareTo((a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0));
          if (docs.isEmpty) return const AppCard(child: EmptyState(title:'No appointments yet', body:'Book a verified professional and your appointments will show here.', image:'../shared/assets/images/home-visit.jpg'));
          return Column(children: docs.map((d){
            final m=d.data(); final status=(m['status']??'PENDING').toString();
            final color = status=='CONFIRMED'?AppColors.success:status=='PENDING'?AppColors.warning:status=='COMPLETED'?AppColors.primary:AppColors.error;
            return Padding(padding: const EdgeInsets.only(bottom:12), child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
              Row(children:[Expanded(child: Text((m['professionalName']??'Professional').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.ink))), StatusPill(status, fg: color, bg: color.withOpacity(.1))]),
              const SizedBox(height:8),
              Text('Booking: ${m['bookingId'] ?? '-'}'),
              Text('Date: ${m['date'] ?? '-'}   Time: ${m['slotTime'] ?? m['time'] ?? '-'}'),
              Text('Address: ${m['address'] ?? '-'}'),
              if ((m['cancelReason'] ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top:6), child: Text('Reason: ${m['cancelReason']}', style: const TextStyle(color: AppColors.error))),
              const SizedBox(height:12),
              if (status == 'PENDING' || status == 'CONFIRMED') OutlinedButton(onPressed: ()=>_cancel(context, d.id, m['professionalId']?.toString(), m['date']?.toString(), m['slotTime']?.toString()), child: const Text('Cancel appointment')),
            ])));
          }).toList());
        },
      ),
    ]));
  }
}
