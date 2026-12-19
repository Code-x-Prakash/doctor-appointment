import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appointment.dart';
import '../../providers/auth_provider.dart';
import '../../services/appointment_service.dart';
import '../../widgets/appointment_card.dart';
import '../../widgets/common.dart';

class DoctorAppointmentsScreen extends StatefulWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  State<DoctorAppointmentsScreen> createState() => _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState extends State<DoctorAppointmentsScreen> {
  static const _filters = ['UPCOMING', 'COMPLETED', 'CLOSED', 'ALL'];

  late final Stream<List<Appointment>> _stream;
  String _filter = 'UPCOMING';

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().appUser!.uid;
    _stream = AppointmentService().watchForDoctor(uid);
  }

  String _label(String f) {
    switch (f) {
      case 'UPCOMING':
        return 'Upcoming';
      case 'COMPLETED':
        return 'Completed';
      case 'CLOSED':
        return 'Cancelled / Rejected';
      default:
        return 'All';
    }
  }

  List<Appointment> _apply(List<Appointment> all) {
    switch (_filter) {
      case 'UPCOMING':
        return all.where((a) => a.isOpen).toList();
      case 'COMPLETED':
        return all.where((a) => a.status == AppointmentStatus.completed).toList().reversed.toList();
      case 'CLOSED':
        return all
            .where((a) =>
                a.status == AppointmentStatus.cancelled || a.status == AppointmentStatus.rejected)
            .toList()
            .reversed
            .toList();
      default:
        return all.reversed.toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FilterChips(
          values: _filters,
          selected: _filter,
          labelOf: _label,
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
              final items = _apply(snap.data!);
              if (items.isEmpty) {
                return const EmptyState(icon: Icons.inbox_outlined, message: 'Nothing to show here.');
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                itemCount: items.length,
                itemBuilder: (_, i) =>
                    AppointmentCard(appointment: items[i], perspective: Perspective.doctor),
              );
            },
          ),
        ),
      ],
    );
  }
}
