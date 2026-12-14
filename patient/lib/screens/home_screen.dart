import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'professionals_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = SessionService();
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: session.profileStream(),
        builder: (context, snap) {
          final name = (snap.data?.data()?['fullName'] ?? 'there').toString();
          return BrandHeader(title: 'Assalam-o-Alaikum, $name', subtitle: 'Find verified healthcare professionals and book care at home.', image: '../shared/assets/images/doctor-female.jpg');
        },
      ),
      const SizedBox(height: 18),
      Text('Services', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.25, children: [
        _service(context, 'Doctors', Icons.medical_information_rounded, 'Doctor', '../shared/assets/images/doctor-consult.jpg'),
        _service(context, 'Nurses', Icons.health_and_safety_rounded, 'Nurse', '../shared/assets/images/nurse-care.jpg'),
        _service(context, 'Physio', Icons.accessibility_new_rounded, 'Physiotherapist', '../shared/assets/images/physio.jpg'),
        _service(context, 'Home Care', Icons.home_rounded, 'Home Care Assistant', '../shared/assets/images/home-visit.jpg'),
      ]),
      const SizedBox(height: 20),
      Row(children:[Expanded(child: Text('Top professionals', style: Theme.of(context).textTheme.titleLarge)), TextButton(onPressed: ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>const ProfessionalsScreen(showBack:true))), child: const Text('See all'))]),
      const SizedBox(height: 8),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('professionals').where('status', isEqualTo: 'APPROVED').limit(10).snapshots(),
        builder: (context, snap) {
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const AppCard(child: EmptyState(title: 'No professionals yet', body: 'Approved professionals will appear here automatically.', image: '../shared/assets/images/doctor-male.jpg'));
          return Column(children: docs.take(3).map((d) => _proCard(context, d.data(), d.id)).toList());
        },
      ),
    ]));
  }

  Widget _service(BuildContext context, String title, IconData icon, String profession, String image) {
    return InkWell(borderRadius: BorderRadius.circular(20), onTap: ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>ProfessionalsScreen(initialProfession: profession, showBack:true))), child: Ink(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover)),
      child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors:[Colors.black.withOpacity(.15), AppColors.primary.withOpacity(.72)], begin: Alignment.topCenter, end: Alignment.bottomCenter)), padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children:[Icon(icon,color:Colors.white), const SizedBox(height:8), Text(title, style: const TextStyle(color: Colors.white,fontWeight: FontWeight.w800,fontSize:16))])),
    ));
  }

  static Widget _proCard(BuildContext context, Map<String, dynamic> m, String id) {
    final name = (m['fullName'] ?? 'Professional').toString();
    final spec = (m['specialty'] ?? m['profession'] ?? '').toString();
    final city = (m['city'] ?? '').toString();
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: AppCard(onTap: ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>ProfessionalDetailScreen(proId: id, data: m))), child: Row(children:[
      ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('../shared/assets/images/doctor-male.jpg', width: 72, height: 72, fit: BoxFit.cover)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text(name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 16)),
        const SizedBox(height: 4), Text(spec), const SizedBox(height: 4), Text(city, style: const TextStyle(fontSize: 12)),
      ])),
      const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
    ])));
  }
}
