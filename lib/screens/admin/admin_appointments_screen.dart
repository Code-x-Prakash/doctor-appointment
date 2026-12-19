import 'package:flutter/material.dart';
import '../../models/appointment.dart';
import '../../services/appointment_service.dart';
import '../../widgets/appointment_card.dart';
import '../../widgets/common.dart';

class AdminAppointmentsScreen extends StatefulWidget {
  const AdminAppointmentsScreen({super.key});

  @override
  State<AdminAppointmentsScreen> createState() => _AdminAppointmentsScreenState();
}

class _AdminAppointmentsScreenState extends State<AdminAppointmentsScreen> {
  late final Stream<List<Appointment>> _stream;
  String _filter = 'ALL';

  @override
  void initState() {
    super.initState();
    _stream = AppointmentService().watchAll();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FilterChips(
          values: ['ALL', ...AppointmentStatus.all],
          selected: _filter,
          labelOf: (v) => v == 'ALL' ? 'All' : AppointmentStatus.label(v),
          onSelected: (v) => setState(() => _filter = v),
        ),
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

              final items = snap.data!
                  .where((a) => _filter == 'ALL' || a.status == _filter)
                  .toList()
                  .reversed
                  .toList();
              if (items.isEmpty) {
                return const EmptyState(icon: Icons.inbox_outlined, message: 'No appointments in this view.');
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                itemCount: items.length,
                itemBuilder: (_, i) =>
                    AppointmentCard(appointment: items[i], perspective: Perspective.admin),
              );
            },
          ),
        ),
      ],
    );
  }
}
