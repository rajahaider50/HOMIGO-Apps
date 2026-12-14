import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';

class ProfessionalsScreen extends StatefulWidget {
  final String? initialProfession;
  final bool showBack;
  const ProfessionalsScreen({super.key, this.initialProfession, this.showBack=false});
  @override State<ProfessionalsScreen> createState() => _ProfessionalsScreenState();
}
class _ProfessionalsScreenState extends State<ProfessionalsScreen> {
  String _q = '';
  String _profession = 'All';
  String _city = 'All';

  @override void initState(){ super.initState(); _profession = widget.initialProfession ?? 'All'; }

  @override
  Widget build(BuildContext context) {
    final q = FirebaseFirestore.instance.collection('professionals').where('status', isEqualTo: 'APPROVED');
    return Scaffold(
      appBar: widget.showBack ? AppBar(title: const Text('Find professionals')) : null,
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
        if (!widget.showBack) Text('Professionals', style: Theme.of(context).textTheme.headlineMedium),
        if (!widget.showBack) const SizedBox(height: 6),
        const Text('Browse verified professionals approved by Homigo admin.'),
        const SizedBox(height: 14),
        TextField(decoration: fieldDeco('Search name or specialty', icon: Icons.search_rounded), onChanged: (v)=>setState(()=>_q=v.trim().toLowerCase())),
        const SizedBox(height: 10),
        Row(children:[
          Expanded(child: DropdownButtonFormField<String>(value: _profession, decoration: fieldDeco('Profession'), items: ['All', ...AppConfig.professions].map((e)=>DropdownMenuItem(value:e, child: Text(e))).toList(), onChanged:(v)=>setState(()=>_profession=v!))),
          const SizedBox(width: 10),
          Expanded(child: DropdownButtonFormField<String>(value: _city, decoration: fieldDeco('City'), items: ['All', ...AppConfig.cities].map((e)=>DropdownMenuItem(value:e, child: Text(e))).toList(), onChanged:(v)=>setState(()=>_city=v!))),
        ]),
        const SizedBox(height: 14),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: q.snapshots(),
          builder: (context, snap) {
            var docs = snap.data?.docs ?? [];
            docs = docs.where((d){
              final m=d.data();
              final name=(m['fullName']??'').toString().toLowerCase();
              final spec=(m['specialty']??'').toString().toLowerCase();
              final prof=(m['profession']??m['professionType']??'').toString();
              final city=(m['city']??'').toString();
              if (_q.isNotEmpty && !name.contains(_q) && !spec.contains(_q)) return false;
              if (_profession!='All' && prof!=_profession) return false;
              if (_city!='All' && city!=_city) return false;
              return true;
            }).toList();
            if (docs.isEmpty) return const AppCard(child: EmptyState(title: 'No professionals found', body: 'Try changing filters. Only admin-approved professionals appear here.', image: '../shared/assets/images/doctor-consult.jpg'));
            return Column(children: docs.map((d)=>HomeScreen._proCard(context, d.data(), d.id)).toList());
          },
        ),
      ])),
    );
  }
}
