import 'package:flutter/material.dart';
import 'doctor_appointments_screen.dart';
import 'doctor_dashboard_screen.dart';
import 'doctor_profile_screen.dart';
import 'schedule_screen.dart';

class DoctorShell extends StatefulWidget {
  const DoctorShell({super.key});

  @override
  State<DoctorShell> createState() => _DoctorShellState();
}

class _DoctorShellState extends State<DoctorShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    const titles = ['Dashboard', 'Appointments', 'My Schedule', 'My Profile'];
    return Scaffold(
      appBar: AppBar(title: Text('Doctor  |  ${titles[_index]}')),
      body: IndexedStack(
        index: _index,
        children: const [
          DoctorDashboardScreen(),
          DoctorAppointmentsScreen(),
          ScheduleScreen(),
          DoctorProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'Appointments'),
          NavigationDestination(icon: Icon(Icons.schedule), label: 'Schedule'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
