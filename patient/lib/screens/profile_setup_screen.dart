import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'auth_gate.dart';

class PatientProfileSetupScreen extends StatefulWidget {
  final Map<String, dynamic> initial;
  const PatientProfileSetupScreen({super.key, required this.initial});
  @override State<PatientProfileSetupScreen> createState() => _PatientProfileSetupScreenState();
}
class _PatientProfileSetupScreenState extends State<PatientProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial['fullName']?.toString() ?? '');
  late final _age = TextEditingController(text: widget.initial['age']?.toString() ?? '');
  late final _notes = TextEditingController(text: widget.initial['medicalNotes']?.toString() ?? '');
  late final _emName = TextEditingController(text: (widget.initial['emergencyContact'] is Map ? (widget.initial['emergencyContact']['name'] ?? '') : '').toString());
  late final _emPhone = TextEditingController(text: (widget.initial['emergencyContact'] is Map ? (widget.initial['emergencyContact']['phone'] ?? '') : '').toString());
  String _city = 'Lahore';
  String _gender = 'MALE';
  bool _loading=false; String? _error;

  @override void initState(){ super.initState(); _city = widget.initial['city']?.toString() ?? _city; _gender = widget.initial['gender']?.toString() ?? _gender; }

  Future<void> _save() async {
    if(!_form.currentState!.validate()) return;
    setState((){_loading=true;_error=null;});
    try {
      await SessionService().saveProfile({
        'fullName': _name.text.trim(),
        'age': int.tryParse(_age.text.trim()),
        'gender': _gender,
        'city': _city,
        'medicalNotes': _notes.text.trim(),
        'emergencyContact': {'name': _emName.text.trim(), 'phone': _emPhone.text.trim()},
        'status': 'ACTIVE',
      });
      if(!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_)=>const AuthGate()), (_)=>false);
    } catch(e){ setState(()=>_error=e.toString()); } finally { if(mounted) setState(()=>_loading=false); }
  }

  @override Widget build(BuildContext context){
    return Scaffold(appBar: AppBar(title: const Text('Your profile')), body: SafeArea(child: Form(key:_form, child: ListView(padding: const EdgeInsets.all(20), children:[
      const BrandHeader(title:'Complete your profile', subtitle:'This helps professionals understand who needs care.', image:'../shared/assets/images/care-hero.jpg'),
      const SizedBox(height:18),
      AppCard(child: Column(children:[
        TextFormField(controller:_name, decoration: fieldDeco('Full name', icon: Icons.person_rounded), validator:(v)=>v==null||v.trim().length<3?'Enter your full name':null),
        const SizedBox(height:12),
        TextFormField(controller:_age, keyboardType: TextInputType.number, decoration: fieldDeco('Age', icon: Icons.cake_rounded), validator:(v)=>int.tryParse(v??'')==null?'Enter age':null),
        const SizedBox(height:12),
        DropdownButtonFormField<String>(value:_gender, decoration: fieldDeco('Gender'), items: const [DropdownMenuItem(value:'MALE',child:Text('Male')),DropdownMenuItem(value:'FEMALE',child:Text('Female')),DropdownMenuItem(value:'OTHER',child:Text('Other'))], onChanged:(v)=>setState(()=>_gender=v!)),
        const SizedBox(height:12),
        DropdownButtonFormField<String>(value:_city, decoration: fieldDeco('City'), items: AppConfig.cities.map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(), onChanged:(v)=>setState(()=>_city=v!)),
        const SizedBox(height:12),
        TextFormField(controller:_notes, maxLines:3, decoration: fieldDeco('Medical notes (optional)', hint:'e.g. Diabetes, allergy')),
        const SizedBox(height:12),
        TextFormField(controller:_emName, decoration: fieldDeco('Emergency contact name (optional)')),
        const SizedBox(height:12),
        TextFormField(controller:_emPhone, keyboardType: TextInputType.phone, decoration: fieldDeco('Emergency contact phone (optional)')),
        if(_error!=null) Padding(padding: const EdgeInsets.only(top:10), child: Text(_error!, style: const TextStyle(color: AppColors.error))),
        const SizedBox(height:16),
        PrimaryBtn(label:'Save profile', loading:_loading, icon: Icons.check_circle_rounded, onPressed:_save),
      ])),
    ]))));
  }
}
