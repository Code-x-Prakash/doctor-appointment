import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/appointment.dart';
import '../../models/app_user.dart';
import '../../utils/time_utils.dart';
import '../../widgets/common.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<List<int>> _counts;

  @override
  void initState() {
    super.initState();
    _counts = _load();
  }

  Future<int> _count(Query<Map<String, dynamic>> q) async {
    final snap = await q.count().get();
    return snap.count ?? 0;
  }

  Future<List<int>> _load() {
    final db = FirebaseFirestore.instance;
    final appointments = db.collection('appointments');
    return Future.wait([
      _count(db.collection('doctors')),
      _count(db.collection('users').where('role', isEqualTo: UserRole.patient)),
      _count(appointments),
      _count(appointments.where('date', isEqualTo: dateKey(DateTime.now()))),
      _count(appointments.where('status', isEqualTo: AppointmentStatus.pending)),
      _count(appointments.where('status', isEqualTo: AppointmentStatus.confirmed)),
      _count(appointments.where('status', isEqualTo: AppointmentStatus.completed)),
      _count(appointments.where('status', whereIn: [
        AppointmentStatus.cancelled,
        AppointmentStatus.rejected,
      ])),
    ]);
  }

  Future<void> _refresh() async {
    setState(() => _counts = _load());
    await _counts;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<int>>(
        future: _counts,
        builder: (context, snap) {
          if (snap.hasError) {
            return ListView(
              children: [
                EmptyState(
                  icon: Icons.error_outline,
                  message: 'Could not load statistics.\n${snap.error}',
                ),
              ],
            );
          }
          final v = snap.hasData ? snap.data!.map((e) => '$e').toList() : List.filled(8, '...');

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  StatCard(icon: Icons.medical_services, label: 'Doctors', value: v[0], color: Colors.teal),
                  StatCard(icon: Icons.people, label: 'Patients', value: v[1], color: Colors.indigo),
                  StatCard(icon: Icons.event_note, label: 'Total appointments', value: v[2], color: Colors.blue.shade700),
                  StatCard(icon: Icons.today, label: "Today's appointments", value: v[3], color: Colors.deepPurple),
                  StatCard(icon: Icons.pending_actions, label: 'Pending', value: v[4], color: Colors.amber.shade800),
                  StatCard(icon: Icons.event_available, label: 'Confirmed', value: v[5], color: Colors.lightBlue.shade700),
                  StatCard(icon: Icons.task_alt, label: 'Completed', value: v[6], color: Colors.green.shade700),
                  StatCard(icon: Icons.event_busy, label: 'Cancelled / Rejected', value: v[7], color: Colors.red.shade700),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Pull down to refresh the statistics',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
