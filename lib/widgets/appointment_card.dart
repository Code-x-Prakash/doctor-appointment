import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../screens/shared/appointment_detail_screen.dart';
import '../utils/helpers.dart';
import '../utils/time_utils.dart';
import 'appointment_actions.dart';
import 'common.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final String perspective;
  final bool showActions;

  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.perspective,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    String title;
    String subtitle;
    if (perspective == Perspective.patient) {
      title = drName(a.doctorName);
      subtitle = a.specialty;
    } else if (perspective == Perspective.doctor) {
      title = a.patientName;
      subtitle = a.patientPhone;
    } else {
      title = '${a.patientName} with ${drName(a.doctorName)}';
      subtitle = a.specialty;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AppointmentDetailScreen(appointmentId: a.id, perspective: perspective),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(subtitle, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: a.status),
                ],
              ),
              const SizedBox(height: 10),
              InfoRow(icon: Icons.calendar_today_outlined, text: displayDate(a.startAt)),
              InfoRow(
                icon: Icons.access_time,
                text: '${display12(a.startTime)} - ${display12(a.endTime)}',
              ),
              if (a.reason.isNotEmpty)
                InfoRow(icon: Icons.notes_outlined, text: a.reason),
              if (showActions && a.isOpen && perspective != Perspective.patient)
                AppointmentActions(appointment: a, perspective: perspective),
            ],
          ),
        ),
      ),
    );
  }
}
