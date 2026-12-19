import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../services/doctor_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import 'doctor_detail_screen.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  late final Stream<List<Doctor>> _stream;
  String _search = '';
  String _specialty = 'All';

  @override
  void initState() {
    super.initState();
    _stream = DoctorService().watchDoctors();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Doctor>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return EmptyState(
            icon: Icons.error_outline,
            message: 'Could not load doctors.\n${snap.error}',
          );
        }
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());

        final active = snap.data!.where((d) => d.isActive).toList();
        final specialties = <String>{
          for (final d in active)
            if (d.specialty.trim().isNotEmpty) d.specialty.trim(),
        }.toList()
          ..sort();

        if (_specialty != 'All' && !specialties.contains(_specialty)) {
          _specialty = 'All';
        }

        final q = _search.trim().toLowerCase();
        final filtered = active.where((d) {
          final matchesSpecialty = _specialty == 'All' || d.specialty.trim() == _specialty;
          final matchesSearch = q.isEmpty ||
              d.name.toLowerCase().contains(q) ||
              d.specialty.toLowerCase().contains(q) ||
              d.qualification.toLowerCase().contains(q);
          return matchesSpecialty && matchesSearch;
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: const InputDecoration(
                  hintText: 'Search by doctor or specialty',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            FilterChips(
              values: ['All', ...specialties],
              selected: _specialty,
              labelOf: (v) => v,
              onSelected: (v) => setState(() => _specialty = v),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyState(icon: Icons.person_search, message: 'No doctors found.')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => _DoctorCard(doctor: filtered[i]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final Doctor doctor;
  const _DoctorCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    final d = doctor;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: d)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              DoctorAvatar(photo: d.photo, name: d.name, radius: 32),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      drName(d.name),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      d.specialty,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      d.qualification,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text('${d.experience} yrs experience',
                            style: const TextStyle(fontSize: 12.5)),
                        const Spacer(),
                        Text(formatFee(d.fee),
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                      ],
                    ),
                    if (!d.acceptingAppointments)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Not accepting appointments',
                          style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
