import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../services/doctor_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import 'doctor_form_screen.dart';

class AdminDoctorsScreen extends StatefulWidget {
  const AdminDoctorsScreen({super.key});

  @override
  State<AdminDoctorsScreen> createState() => _AdminDoctorsScreenState();
}

class _AdminDoctorsScreenState extends State<AdminDoctorsScreen> {
  final _service = DoctorService();
  late final Stream<List<Doctor>> _stream;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _stream = _service.watchDoctors();
  }

  Future<void> _toggle(Doctor d, bool value) async {
    try {
      await _service.setActive(d.id, value);
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    }
  }

  void _openForm([Doctor? d]) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DoctorFormScreen(doctor: d)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add doctor'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                hintText: 'Search doctors',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Doctor>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return EmptyState(
                    icon: Icons.error_outline,
                    message: 'Could not load doctors.\n${snap.error}',
                  );
                }
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());

                final q = _search.trim().toLowerCase();
                final list = snap.data!
                    .where((d) =>
                        q.isEmpty ||
                        d.name.toLowerCase().contains(q) ||
                        d.specialty.toLowerCase().contains(q) ||
                        d.email.toLowerCase().contains(q))
                    .toList();

                if (list.isEmpty) {
                  return const EmptyState(
                    icon: Icons.medical_services_outlined,
                    message: 'No doctors yet. Tap "Add doctor" to create an account.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final d = list[i];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            DoctorAvatar(photo: d.photo, name: d.name, radius: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(drName(d.name),
                                      style: const TextStyle(fontWeight: FontWeight.w800)),
                                  Text('${d.specialty}  |  ${formatFee(d.fee)}',
                                      style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5)),
                                  Text(d.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                  Row(
                                    children: [
                                      Switch(
                                        value: d.isActive,
                                        onChanged: (v) => _toggle(d, v),
                                      ),
                                      Text(d.isActive ? 'Active' : 'Deactivated',
                                          style: const TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _openForm(d),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
