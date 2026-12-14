import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'auth_gate.dart';

class ProfileSetupScreen extends StatefulWidget {
  final Map<String, dynamic> initial;
  const ProfileSetupScreen({super.key, required this.initial});
  @override State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}
class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial['fullName']?.toString() ?? '');
  late final _email = TextEditingController(text: widget.initial['email']?.toString() ?? '');
  late final _license = TextEditingController(text: widget.initial['licenseNo']?.toString() ?? '');
  late final _fee = TextEditingController(text: widget.initial['feePKR']?.toString() ?? '');
  late final _bio = TextEditingController(text: widget.initial['bio']?.toString() ?? '');
  String _city = 'Lahore';
  String _profession = 'Doctor';
  String _specialty = 'General Physician';
  String _gender = 'MALE';
  String _workMode = 'HOME';
  double _experience = 2;
  bool _loading = false; String? _error;

  @override void initState(){
    super.initState();
    _city = widget.initial['city']?.toString() ?? _city;
    _profession = widget.initial['professionType']?.toString() ?? widget.initial['profession']?.toString() ?? _profession;
    final specs = AppConfig.specialties[_profession] ?? ['General'];
    _specialty = widget.initial['specialty']?.toString() ?? specs.first;
    _gender = widget.initial['gender']?.toString() ?? _gender;
    _workMode = widget.initial['workMode']?.toString() ?? _workMode;
    _experience = double.tryParse('${widget.initial['experienceYears'] ?? 2}') ?? 2;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await SessionService().saveProfile({
        'fullName': _name.text.trim(),
        'email': _email.text.trim(),
        'city': _city,
        'gender': _gender,
        'professionType': _profession,
        'profession': _profession,
        'specialty': _specialty,
        'licenseNo': _license.text.trim(),
        'experienceYears': _experience.round(),
        'workMode': _workMode,
        'feePKR': int.tryParse(_fee.text.trim()),
        'bio': _bio.text.trim(),
        'status': widget.initial['status'] ?? 'PENDING',
        'searchName': _name.text.trim().toLowerCase(),
      });
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_)=>const AuthGate()), (_)=>false);
    } catch (e) { setState(()=>_error=e.toString()); }
    finally { if(mounted) setState(()=>_loading=false); }
  }

  @override Widget build(BuildContext context) {
    final specs = AppConfig.specialties[_profession] ?? ['General'];
    if (!specs.contains(_specialty)) _specialty = specs.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Complete your profile')),
      body: SafeArea(child: Form(key: _form, child: ListView(padding: const EdgeInsets.all(20), children: [
        const BrandHeader(title: 'Set up your professional profile', subtitle: 'Real profile details help admin verify you and patients trust you.', image: '../shared/assets/images/doctor-consult.jpg'),
        const SizedBox(height: 18),
        AppCard(child: Column(children: [
          TextFormField(controller: _name, decoration: fieldDeco('Full name', icon: Icons.person_rounded), validator: (v)=>v==null||v.trim().length<3?'Enter your full name':null),
          const SizedBox(height: 12),
          TextFormField(controller: _email, decoration: fieldDeco('Email (optional)', icon: Icons.email_rounded)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: _gender, decoration: fieldDeco('Gender'), items: const [DropdownMenuItem(value:'MALE',child:Text('Male')),DropdownMenuItem(value:'FEMALE',child:Text('Female')),DropdownMenuItem(value:'OTHER',child:Text('Other'))], onChanged: (v)=>setState(()=>_gender=v!)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: _city, decoration: fieldDeco('City'), items: AppConfig.cities.map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(), onChanged: (v)=>setState(()=>_city=v!)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: _profession, decoration: fieldDeco('Profession'), items: AppConfig.professions.map((c)=>DropdownMenuItem(value:c,child:Text(c.replaceAll('_',' ')))).toList(), onChanged: (v)=>setState(()=>_profession=v!)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: _specialty, decoration: fieldDeco('Specialty'), items: specs.map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(), onChanged: (v)=>setState(()=>_specialty=v!)),
          const SizedBox(height: 12),
          TextFormField(controller: _license, decoration: fieldDeco('License / registration no. (optional)', icon: Icons.badge_rounded)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: _workMode, decoration: fieldDeco('Work mode'), items: const [DropdownMenuItem(value:'HOME',child:Text('Home visit')),DropdownMenuItem(value:'CLINIC',child:Text('Clinic')),DropdownMenuItem(value:'BOTH',child:Text('Both'))], onChanged: (v)=>setState(()=>_workMode=v!)),
          const SizedBox(height: 12),
          TextFormField(controller: _fee, keyboardType: TextInputType.number, decoration: fieldDeco('Fee PKR (optional)', icon: Icons.payments_rounded)),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerLeft, child: Text('Experience: ${_experience.round()} years', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink))),
          Slider(value: _experience, min: 0, max: 40, divisions: 40, activeColor: AppColors.primary, label: '${_experience.round()} years', onChanged: (v)=>setState(()=>_experience=v)),
          TextFormField(controller: _bio, maxLines: 4, maxLength: 300, decoration: fieldDeco('Short bio', hint: 'Tell patients about your experience and care style')),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: AppColors.error))),
          const SizedBox(height: 16),
          PrimaryBtn(label: 'Save profile for review', loading: _loading, icon: Icons.check_circle_rounded, onPressed: _save),
        ])),
      ]))),
    );
  }
}
