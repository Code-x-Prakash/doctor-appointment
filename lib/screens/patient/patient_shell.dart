import 'package:flutter/material.dart';
import '../../config/app_config.dart';
import 'doctors_screen.dart';
import 'my_appointments_screen.dart';
import 'patient_profile_screen.dart';

class PatientShell extends StatefulWidget {
  const PatientShell({super.key});

  @override
  State<PatientShell> createState() => _PatientShellState();
}

class _PatientShellState extends State<PatientShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final titles = [AppConfig.appName, 'My Appointments', 'My Profile'];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index])),
      body: IndexedStack(
        index: _index,
        children: const [
          DoctorsScreen(),
          MyAppointmentsScreen(),
          PatientProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.medical_services_outlined), label: 'Doctors'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'Appointments'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
