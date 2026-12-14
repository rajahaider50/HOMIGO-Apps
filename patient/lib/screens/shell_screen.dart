import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'professionals_screen.dart';
import 'appointments_screen.dart';
import 'patient_profile_screen.dart';

class PatientShell extends StatefulWidget {
  const PatientShell({super.key});
  @override State<PatientShell> createState() => _PatientShellState();
}
class _PatientShellState extends State<PatientShell> {
  int _i = 0;
  final _pages = const [HomeScreen(), ProfessionalsScreen(), PatientAppointmentsScreen(), PatientProfileScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(duration: const Duration(milliseconds: 280), switchInCurve: Curves.easeOutCubic, child: KeyedSubtree(key: ValueKey(_i), child: _pages[_i])),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i, onDestinationSelected: (i)=>setState(()=>_i=i), backgroundColor: Colors.white, indicatorColor: AppColors.tealTint,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.medical_services_outlined), selectedIcon: Icon(Icons.medical_services_rounded), label: 'Professionals'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'Appointments'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
