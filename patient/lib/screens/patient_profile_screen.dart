import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'profile_setup_screen.dart';

class PatientProfileScreen extends StatelessWidget {
  const PatientProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = SessionService();
    return SafeArea(child: StreamBuilder(
      stream: session.profileStream(),
      builder: (context, snap) {
        final m = snap.data?.data() ?? {};
        String v(String k) => (m[k] ?? '').toString().isEmpty ? '-' : m[k].toString();
        return ListView(padding: const EdgeInsets.all(20), children: [
          Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 14),
          AppCard(child: Column(children:[
            Row(children:[CircleAvatar(radius: 34, backgroundColor: AppColors.tealTint, child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 34)), const SizedBox(width:14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(v('fullName'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.ink)), const SizedBox(height:4), Text('${v('city')} • ${v('phone')}')]))]),
            const SizedBox(height:16),
            _row('Age', v('age')), _row('Gender', v('gender')), _row('Medical notes', v('medicalNotes')),
          ])),
          const SizedBox(height: 14),
          PrimaryBtn(label:'Edit profile', icon: Icons.edit_rounded, onPressed: ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>PatientProfileSetupScreen(initial:m)))),
          const SizedBox(height:10),
          SecondaryBtn(label:'Sign out', icon: Icons.logout_rounded, onPressed: ()=>session.signOut()),
          const SizedBox(height: 18),
          const Text('Emergency: if there is danger to life, call 1122 immediately.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.error)),
        ]);
      },
    ));
  }
  Widget _row(String k,String v)=>Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children:[SizedBox(width:110,child:Text(k, style: const TextStyle(color: AppColors.slate))), Expanded(child: Text(v, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)))]));
}
