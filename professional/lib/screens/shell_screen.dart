import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'appointments_screen.dart';
import 'availability_screen.dart';
import 'pro_profile_screen.dart';

class ProShell extends StatefulWidget {
  const ProShell({super.key});
  @override State<ProShell> createState() => _ProShellState();
}
class _ProShellState extends State<ProShell> {
  int _i = 0;
  final _pages = const [DashboardScreen(), ProAppointmentsScreen(), AvailabilityScreen(), ProProfileScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(duration: const Duration(milliseconds: 280), switchInCurve: Curves.easeOutCubic, switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(key: ValueKey(_i), child: _pages[_i])),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (i) => setState(() => _i = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tealTint,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'Appointments'),
          NavigationDestination(icon: Icon(Icons.schedule_outlined), selectedIcon: Icon(Icons.schedule_rounded), label: 'Availability'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
