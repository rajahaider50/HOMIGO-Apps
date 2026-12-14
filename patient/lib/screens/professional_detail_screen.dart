import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/native_bridge.dart';
import '../widgets/ui.dart';
import 'booking_screen.dart';

class ProfessionalDetailScreen extends StatelessWidget {
  final String proId;
  final Map<String, dynamic> data;
  const ProfessionalDetailScreen({super.key, required this.proId, required this.data});

  @override
  Widget build(BuildContext context) {
    final name = (data['fullName'] ?? 'Professional').toString();
    final spec = (data['specialty'] ?? '').toString();
    final prof = (data['profession'] ?? data['professionType'] ?? '').toString();
    final city = (data['city'] ?? '').toString();
    final fee = data['feePKR'];
    final bio = (data['bio'] ?? '').toString();
    return Scaffold(
      appBar: AppBar(title: const Text('Professional profile')),
      bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20,8,20,16), child: PrimaryBtn(label: 'Book appointment', icon: Icons.calendar_month_rounded, onPressed: ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>BookingScreen(proId: proId, pro: data)))))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        ClipRRect(borderRadius: BorderRadius.circular(28), child: Image.asset('../shared/assets/images/doctor-hero.jpg', height: 220, fit: BoxFit.cover)),
        const SizedBox(height: 16),
        Text(name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('$prof • $spec'),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          StatusPill(city, fg: AppColors.primary, bg: AppColors.tealTint),
          StatusPill((data['workMode'] ?? 'HOME').toString(), fg: AppColors.accent, bg: AppColors.accentTint),
          if (fee != null) StatusPill('PKR $fee', fg: AppColors.success, bg: AppColors.successTint),
        ]),
        const SizedBox(height: 14),
        Row(children:[
          Expanded(child: SecondaryBtn(label:'Call', icon: Icons.call_rounded, onPressed: (){ final phone=(data['phone']??'').toString(); if(phone.isNotEmpty) NativeBridge.openDialer(phone); })),
          const SizedBox(width: 10),
          Expanded(child: SecondaryBtn(label:'Share', icon: Icons.share_rounded, onPressed: ()=>NativeBridge.shareText('Homigo Care professional: $name ($spec, $city)'))),
        ]),
        const SizedBox(height: 18),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(bio.isEmpty ? 'This professional has not added a bio yet.' : bio),
          const SizedBox(height: 14),
          _row('Experience', '${data['experienceYears'] ?? '-'} years'),
          _row('Availability', data['acceptingBookings'] == false ? 'Not accepting bookings' : 'Accepting bookings'),
          _row('Fee', fee == null ? 'Fee on visit' : 'PKR $fee'),
        ])),
        const SizedBox(height: 90),
      ]),
    );
  }
  Widget _row(String k,String v)=>Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children:[SizedBox(width:110,child:Text(k)), Expanded(child: Text(v, style: const TextStyle(color: AppColors.ink,fontWeight: FontWeight.w600)))]));
}
