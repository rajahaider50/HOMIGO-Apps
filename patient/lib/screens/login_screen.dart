import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'otp_screen.dart';
import 'policy_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false; String? _error; String? _info;
  bool _emailMode = false;
  bool _isSignup = false;

  String get _normalized {
    var p=_phone.text.trim().replaceAll(RegExp(r'[^0-9+]'),'');
    if(p.startsWith('0092')) p='+${p.substring(2)}';
    if(p.startsWith('0')) p='+92${p.substring(1)}';
    if(p.startsWith('92')) p='+$p';
    if(p.startsWith('3')) p='+92$p';
    if(!p.startsWith('+')) p='+92$p';
    return p;
  }

  Future<void> _sendOtp() async {
    setState((){_loading=true;_error=null;_info=null;});
    try {
      final res = await SessionService().sendOtp(_normalized);
      if(!mounted) return;
      setState(()=>_info=res['message']?.toString() ?? 'OTP sent.');
      Navigator.of(context).push(MaterialPageRoute(builder: (_)=>OtpScreen(phone:_normalized)));
    } catch(e){ setState(()=>_error=e.toString()); }
    finally { if(mounted) setState(()=>_loading=false); }
  }

  Future<void> _emailAuth() async {
    setState((){_loading=true;_error=null;_info=null;});
    try {
      if (_isSignup) {
        await SessionService().emailSignUp(_email.text.trim(), _password.text.trim());
      } else {
        await SessionService().emailSignIn(_email.text.trim(), _password.text.trim());
      }
      if(!mounted) return;
    } catch(e){ setState(()=>_error=e.toString()); }
    finally { if(mounted) setState(()=>_loading=false); }
  }

  Future<void> _forgot() async {
    final email=_email.text.trim();
    if(email.isEmpty){ setState(()=>_error='Enter your email first.'); return; }
    setState((){_loading=true;_error=null;});
    try { await SessionService().sendPasswordReset(email); if(mounted) setState(()=>_info='Password reset email sent. Check inbox/spam.'); }
    catch(e){ setState(()=>_error=e.toString()); }
    finally { if(mounted) setState(()=>_loading=false); }
  }

  void _comingSoon(String name){
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name is coming soon. WhatsApp OTP is available now.')));
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children:[
      const SizedBox(height:10),
      const BrandHeader(title:'Welcome to Homigo', subtitle:'Book verified healthcare professionals at home. Create account or sign in.', image:'assets/images/family-care.jpg'),
      const SizedBox(height:18),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[
          Expanded(child: ChoiceChip(label: const Text('WhatsApp OTP'), selected: !_emailMode, onSelected: (_)=>setState(()=>_emailMode=false))),
          const SizedBox(width:8),
          Expanded(child: ChoiceChip(label: const Text('Email'), selected: _emailMode, onSelected: (_)=>setState(()=>_emailMode=true))),
        ]),
        const SizedBox(height:14),
        if(!_emailMode) ...[
          Text('WhatsApp number', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height:8),
          TextField(controller:_phone, keyboardType: TextInputType.phone, decoration: fieldDeco('Phone number', hint:'03XX XXXXXXX', icon: Icons.phone_rounded)),
          const SizedBox(height:8),
          const Text('We will send a real 6-digit OTP on WhatsApp.', style: TextStyle(fontSize:12)),
          const SizedBox(height:14),
          PrimaryBtn(label:'Send OTP on WhatsApp', loading:_loading, icon: Icons.send_rounded, onPressed: _phone.text.trim().isEmpty?null:_sendOtp),
          const SizedBox(height:10),
          OutlinedButton.icon(onPressed: ()=>_comingSoon('SIM SMS OTP'), icon: const Icon(Icons.sms_rounded), label: const Text('Use SIM SMS (Coming soon)')),
        ] else ...[
          Text(_isSignup ? 'Create account with email' : 'Sign in with email', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height:8),
          TextField(controller:_email, keyboardType: TextInputType.emailAddress, decoration: fieldDeco('Email', hint:'you@example.com', icon: Icons.email_rounded)),
          const SizedBox(height:10),
          TextField(controller:_password, obscureText: true, decoration: fieldDeco('Password', hint:'Minimum 6 characters', icon: Icons.lock_rounded)),
          Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _loading?null:_forgot, child: const Text('Forgot password?'))),
          PrimaryBtn(label:_isSignup ? 'Create account' : 'Sign in', loading:_loading, icon: Icons.arrow_forward_rounded, onPressed: (_email.text.trim().isEmpty||_password.text.trim().length<6)?null:_emailAuth),
          const SizedBox(height:8),
          TextButton(onPressed: ()=>setState(()=>_isSignup=!_isSignup), child: Text(_isSignup ? 'Already have account? Sign in' : 'New here? Create account')),
        ],
        if(_info!=null) Padding(padding: const EdgeInsets.only(top:10), child: Text(_info!, style: const TextStyle(color: AppColors.primary))),
        if(_error!=null) Padding(padding: const EdgeInsets.only(top:10), child: Text(_error!, style: const TextStyle(color: AppColors.error))),
      ])),
      const SizedBox(height:14),
      Row(children:[
        Expanded(child: OutlinedButton.icon(onPressed: ()=>_comingSoon('Google sign-in'), icon: const Icon(Icons.g_mobiledata_rounded), label: const Text('Google'))),
        const SizedBox(width:10),
        Expanded(child: OutlinedButton.icon(onPressed: ()=>_comingSoon('Guest mode'), icon: const Icon(Icons.person_outline_rounded), label: const Text('Guest'))),
      ]),
      const SizedBox(height:12),
      Wrap(alignment: WrapAlignment.center, spacing: 8, children:[
        TextButton(onPressed: ()=>Navigator.push(context, MaterialPageRoute(builder: (_)=>const PolicyScreen(title:'Privacy Policy', body: AppPolicies.privacy))), child: const Text('Privacy Policy')),
        TextButton(onPressed: ()=>Navigator.push(context, MaterialPageRoute(builder: (_)=>const PolicyScreen(title:'Terms & Conditions', body: AppPolicies.terms))), child: const Text('Terms & Conditions')),
      ]),
      const SizedBox(height:6),
      const Text('By continuing, you agree to Terms and Privacy Policy.', style: TextStyle(fontSize:12), textAlign: TextAlign.center),
    ]))));
  }
}
