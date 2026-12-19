import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../utils/helpers.dart';
import '../../utils/time_utils.dart';
import '../../widgets/common.dart';
import 'book_appointment_screen.dart';

class DoctorDetailScreen extends StatelessWidget {
  final Doctor doctor;
  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    final d = doctor;
    return Scaffold(
      appBar: AppBar(title: Text(drName(d.name))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: DoctorAvatar(photo: d.photo, name: d.name, radius: 52)),
          const SizedBox(height: 12),
          Text(
            drName(d.name),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          Text(
            d.specialty,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _Metric(label: 'Experience', value: '${d.experience} yrs')),
              const SizedBox(width: 10),
              Expanded(child: _Metric(label: 'Fee', value: formatFee(d.fee))),
              const SizedBox(width: 10),
              Expanded(child: _Metric(label: 'Slot', value: '${d.slotMinutes} min')),
            ],
          ),
          const SectionTitle('About'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoRow(icon: Icons.school_outlined, text: d.qualification),
                  if (d.bio.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(d.bio),
                  ],
                ],
              ),
            ),
          ),
          const SectionTitle('Weekly availability'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (var i = 1; i <= 7; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: Text(weekdayNames[i - 1])),
                          Text(
                            (d.schedule['$i']?.enabled ?? false)
                                ? '${display12(d.schedule['$i']!.start)} - ${display12(d.schedule['$i']!.end)}'
                                : 'Closed',
                            style: TextStyle(
                              color: (d.schedule['$i']?.enabled ?? false)
                                  ? Colors.black87
                                  : Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: d.acceptingAppointments ? 'Book Appointment' : 'Not accepting appointments',
            icon: Icons.event_available,
            onPressed: d.acceptingAppointments
                ? () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => BookAppointmentScreen(doctor: d)),
                    )
                : null,
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
