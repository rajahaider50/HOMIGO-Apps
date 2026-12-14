import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override State<OnboardingScreen> createState() => _OnboardingScreenState();
}
class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _i = 0;
  final _pages = const [
    ('Find Verified Professionals', 'Doctors, nurses, physiotherapists and care providers — verified by Homigo admin.', '../shared/assets/images/doctor-hero.jpg'),
    ('Book in Minutes', 'Choose a service, pick a time slot, and book care at home with confidence.', '../shared/assets/images/home-visit.jpg'),
    ('Safe & Trusted Care', 'Real profiles, real bookings, and clear appointment status updates.', '../shared/assets/images/family-care.jpg'),
  ];

  Future<void> _finish() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('seen_onboarding', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: Column(children: [
        Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _finish, child: const Text('Skip'))),
        Expanded(child: PageView.builder(controller: _pc, itemCount: _pages.length, onPageChanged: (i)=>setState(()=>_i=i), itemBuilder: (_, i){
          final p = _pages[i];
          return Padding(padding: const EdgeInsets.all(24), child: Column(children:[
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(30), child: Stack(fit: StackFit.expand, children:[
              Image.asset(p.$3, fit: BoxFit.cover),
              Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withOpacity(.05), AppColors.primary.withOpacity(.45)], begin: Alignment.topCenter, end: Alignment.bottomCenter))),
              Positioned(left: 20,right: 20,bottom: 20,child: Text(p.$1, style: const TextStyle(color: Colors.white,fontSize: 30,fontWeight: FontWeight.w900,height:1.1))),
            ]))),
            const SizedBox(height: 22),
            Text(p.$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
          ]));
        })),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_pages.length, (i)=>AnimatedContainer(duration: const Duration(milliseconds: 220), margin: const EdgeInsets.all(4), width: _i==i?24:8, height: 8, decoration: BoxDecoration(color: _i==i?AppColors.primary:AppColors.line, borderRadius: BorderRadius.circular(99))))),
        Padding(padding: const EdgeInsets.all(20), child: PrimaryBtn(label: _i == _pages.length-1 ? 'Get Started' : 'Next', icon: Icons.arrow_forward_rounded, onPressed: (){
          if (_i == _pages.length-1) _finish(); else _pc.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
        })),
      ])),
    );
  }
}
