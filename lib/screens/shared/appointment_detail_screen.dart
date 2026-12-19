import 'package:flutter/material.dart';
import '../../models/appointment.dart';
import '../../services/appointment_service.dart';
import '../../utils/helpers.dart';
import '../../utils/time_utils.dart';
import '../../widgets/appointment_actions.dart';
import '../../widgets/common.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final String appointmentId;
  final String perspective;

  const AppointmentDetailScreen({
    super.key,
    required this.appointmentId,
    required this.perspective,
  });

  @override
  State<AppointmentDetailScreen> createState() => _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  late final Stream<Appointment?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = AppointmentService().watchOne(widget.appointmentId);
  }

  Widget _card(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appointment Details')),
      body: StreamBuilder<Appointment?>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.error_outline,
              message: 'Could not load the appointment.\n${snap.error}',
            );
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final a = snap.data;
          if (a == null) {
            return const EmptyState(icon: Icons.search_off, message: 'Appointment not found.');
          }
          final p = widget.perspective;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Text(
                    'Booking #${a.shortId}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  StatusBadge(status: a.status),
                ],
              ),
              const SizedBox(height: 12),
              _card('Schedule', [
                InfoRow(icon: Icons.calendar_today_outlined, text: displayDate(a.startAt)),
                InfoRow(
                  icon: Icons.access_time,
                  text: '${display12(a.startTime)} - ${display12(a.endTime)}',
                ),
                InfoRow(icon: Icons.payments_outlined, text: 'Consultation fee: ${formatFee(a.fee)}'),
              ]),
              _card('Doctor', [
                InfoRow(icon: Icons.medical_services_outlined, text: drName(a.doctorName)),
                InfoRow(icon: Icons.local_hospital_outlined, text: a.specialty),
              ]),
              if (p != Perspective.patient)
                _card('Patient', [
                  InfoRow(icon: Icons.person_outline, text: a.patientName),
                  InfoRow(icon: Icons.phone_outlined, text: a.patientPhone),
                ]),
              _card('Reason for visit', [Text(a.reason.isEmpty ? 'Not provided' : a.reason)]),
              if (a.statusNote.isNotEmpty) _card('Note', [Text(a.statusNote)]),
              if (a.status == AppointmentStatus.completed)
                _card('Consultation summary', [
                  const Text('Diagnosis', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(a.diagnosis.isEmpty ? 'Not recorded' : a.diagnosis),
                  const SizedBox(height: 10),
                  const Text('Prescription', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(a.prescription.isEmpty ? 'Not recorded' : a.prescription),
                ]),
              AppointmentActions(appointment: a, perspective: p),
            ],
          );
        },
      ),
    );
  }
}
