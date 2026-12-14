import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  bool _loading = false; String? _error;
  String get _normalized { var p=_phone.text.trim().replaceAll(RegExp(r'[^0-9+]'),''); if(p.startsWith('0')) p='+92${p.substring(1)}'; if(p.startsWith('92')) p='+$p'; if(!p.startsWith('+')) p='+92$p'; return p; }
  Future<void> _send() async {
    setState((){_loading=true;_error=null;});
    try { await SessionService().sendOtp(_normalized); if(!mounted) return; Navigator.of(context).push(MaterialPageRoute(builder: (_)=>OtpScreen(phone:_normalized))); }
    catch(e){ setState(()=>_error=e.toString()); } finally { if(mounted) setState(()=>_loading=false); }
  }
  @override Widget build(BuildContext context){
    return Scaffold(body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children:[
      const SizedBox(height:10),
      const BrandHeader(title:'Welcome to Homigo', subtitle:'Book verified healthcare professionals at home. Sign in with WhatsApp OTP.', image:'../shared/assets/images/family-care.jpg'),
      const SizedBox(height:22),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('WhatsApp number', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height:8),
        TextField(controller:_phone, keyboardType: TextInputType.phone, decoration: fieldDeco('Phone number', hint:'03XX XXXXXXX', icon: Icons.phone_rounded)),
        if(_error!=null) Padding(padding: const EdgeInsets.only(top:10), child: Text(_error!, style: const TextStyle(color: AppColors.error))),
        const SizedBox(height:18),
        PrimaryBtn(label:'Send OTP on WhatsApp', loading:_loading, icon: Icons.send_rounded, onPressed: _phone.text.trim().isEmpty?null:_send),
      ])),
      const SizedBox(height:16),
      const Text('By continuing, you agree to Terms and Privacy Policy.', style: TextStyle(fontSize:12)),
    ]))));
  }
}
