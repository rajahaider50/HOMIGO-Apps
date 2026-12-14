import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'auth_gate.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});
  @override State<OtpScreen> createState() => _OtpScreenState();
}
class _OtpScreenState extends State<OtpScreen> {
  final _otp = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _verify() async {
    setState(() { _loading = true; _error = null; });
    try {
      await SessionService().verifyOtp(widget.phone, _otp.text.trim());
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AuthGate()), (_) => false);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children: [
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Enter 6-digit code', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('We sent a WhatsApp OTP to ${widget.phone}.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 18),
          TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 6, decoration: fieldDeco('OTP code', hint: '123456', icon: Icons.lock_clock_rounded)),
          if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.error)),
          const SizedBox(height: 10),
          PrimaryBtn(label: 'Verify and continue', loading: _loading, icon: Icons.verified_rounded, onPressed: _otp.text.trim().length < 6 ? null : _verify),
          const SizedBox(height: 10),
          SecondaryBtn(label: 'Resend OTP', icon: Icons.refresh_rounded, onPressed: _loading ? null : () async {
            try { await SessionService().sendOtp(widget.phone); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP sent again.'))); } catch (e) { setState(() => _error = e.toString()); }
          }),
        ])),
      ]))),
    );
  }
}
