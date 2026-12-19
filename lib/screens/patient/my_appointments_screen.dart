import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appointment.dart';
import '../../providers/auth_provider.dart';
import '../../services/appointment_service.dart';
import '../../widgets/appointment_card.dart';
import '../../widgets/common.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  late final Stream<List<Appointment>> _stream;

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().appUser!.uid;
    _stream = AppointmentService().watchForPatient(uid);
  }

  Widget _list(List<Appointment> items, String emptyMessage) {
    if (items.isEmpty) {
      return EmptyState(icon: Icons.event_busy_outlined, message: emptyMessage);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (_, i) => AppointmentCard(
        appointment: items[i],
        perspective: Perspective.patient,
        showActions: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(tabs: [Tab(text: 'Upcoming'), Tab(text: 'Past')]),
          Expanded(
            child: StreamBuilder<List<Appointment>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return EmptyState(
                    icon: Icons.error_outline,
                    message: 'Could not load appointments.\n${snap.error}',
                  );
                }
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());

                final all = snap.data!;
                final upcoming = all.where((a) => a.isUpcoming).toList();
                final past = all.where((a) => !a.isUpcoming).toList().reversed.toList();

                return TabBarView(
                  children: [
                    _list(upcoming, 'You have no upcoming appointments.'),
                    _list(past, 'No past appointments yet.'),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
