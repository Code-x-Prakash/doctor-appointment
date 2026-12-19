import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appointment.dart';
import '../../providers/auth_provider.dart';
import '../../services/appointment_service.dart';
import '../../utils/helpers.dart';
import '../../utils/time_utils.dart';
import '../../widgets/appointment_card.dart';
import '../../widgets/common.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  late final Stream<List<Appointment>> _stream;

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().appUser!.uid;
    _stream = AppointmentService().watchForDoctor(uid);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().appUser;
    return StreamBuilder<List<Appointment>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return EmptyState(
            icon: Icons.error_outline,
            message: 'Could not load data.\n${snap.error}',
          );
        }
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());

        final list = snap.data!;
        final now = DateTime.now();
        final today = dateKey(now);
        final todays = list.where((a) => a.date == today && a.isOpen).toList();
        final pending = list.where((a) => a.status == AppointmentStatus.pending).length;
        final upcoming = list
            .where((a) => a.status == AppointmentStatus.confirmed && a.endAt.isAfter(now))
            .length;
        final completed = list.where((a) => a.status == AppointmentStatus.completed).length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Welcome, ${drName(user?.name ?? '')}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                StatCard(
                  icon: Icons.today,
                  label: "Today's appointments",
                  value: '${todays.length}',
                  color: Colors.teal,
                ),
                StatCard(
                  icon: Icons.pending_actions,
                  label: 'Awaiting confirmation',
                  value: '$pending',
                  color: Colors.amber.shade800,
                ),
                StatCard(
                  icon: Icons.event_available,
                  label: 'Confirmed upcoming',
                  value: '$upcoming',
                  color: Colors.blue.shade700,
                ),
                StatCard(
                  icon: Icons.task_alt,
                  label: 'Completed',
                  value: '$completed',
                  color: Colors.green.shade700,
                ),
              ],
            ),
            const SectionTitle("Today's schedule"),
            if (todays.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: EmptyState(icon: Icons.event_available, message: 'No appointments today.'),
              )
            else
              for (final a in todays)
                AppointmentCard(appointment: a, perspective: Perspective.doctor),
          ],
        );
      },
    );
  }
}
