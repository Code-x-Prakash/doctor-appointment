import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/doctor.dart';
import '../../providers/auth_provider.dart';
import '../../services/appointment_service.dart';
import '../../utils/helpers.dart';
import '../../utils/time_utils.dart';
import '../../widgets/common.dart';

class BookAppointmentScreen extends StatefulWidget {
  final Doctor doctor;
  const BookAppointmentScreen({super.key, required this.doctor});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _service = AppointmentService();
  final _reason = TextEditingController();
  late final List<DateTime> _days;
  late DateTime _selected;
  late Stream<Set<String>> _bookedStream;
  String? _slot;
  bool _booking = false;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _days = List.generate(
      AppConfig.bookingDaysAhead,
      (i) => DateTime(today.year, today.month, today.day + i),
    );
    _selected = _days.firstWhere(
      (d) => widget.doctor.schedule['${d.weekday}']?.enabled ?? false,
      orElse: () => _days.first,
    );
    _bookedStream = _service.watchBookedTimes(widget.doctor.id, dateKey(_selected));
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _selectDay(DateTime d) {
    setState(() {
      _selected = d;
      _slot = null;
      _bookedStream = _service.watchBookedTimes(widget.doctor.id, dateKey(d));
    });
  }

  Future<void> _book() async {
    final slot = _slot;
    final patient = context.read<AuthProvider>().appUser;
    if (slot == null || patient == null) return;
    if (_reason.text.trim().isEmpty) {
      showSnack(context, 'Please describe the reason for your visit.', error: true);
      return;
    }

    setState(() => _booking = true);
    try {
      await _service.book(
        patient: patient,
        doctor: widget.doctor,
        date: _selected,
        startTime: slot,
        reason: _reason.text.trim(),
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).popUntil((r) => r.isFirst);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: const Text('Appointment requested. Track it under the Appointments tab.'),
          backgroundColor: Colors.teal.shade700,
          behavior: SnackBarBehavior.floating,
        ));
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.doctor;
    final day = d.schedule['${_selected.weekday}'];
    final allSlots = day == null ? <String>[] : generateSlots(day, d.slotMinutes);
    final now = DateTime.now();
    final slots = allSlots.where((s) => combineDateTime(_selected, s).isAfter(now)).toList();
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              DoctorAvatar(photo: d.photo, name: d.name, radius: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(drName(d.name),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    Text('${d.specialty}  |  ${formatFee(d.fee)}'),
                  ],
                ),
              ),
            ],
          ),
          const SectionTitle('Select date'),
          SizedBox(
            height: 78,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _days.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final date = _days[i];
                final open = d.schedule['${date.weekday}']?.enabled ?? false;
                final selected = dateKey(date) == dateKey(_selected);
                return GestureDetector(
                  onTap: open ? () => _selectDay(date) : null,
                  child: Container(
                    width: 62,
                    decoration: BoxDecoration(
                      color: selected ? primary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: selected ? primary : Colors.grey.shade300),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('EEE').format(date),
                          style: TextStyle(
                            fontSize: 12,
                            color: selected ? Colors.white : (open ? Colors.black87 : Colors.grey),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : (open ? Colors.black87 : Colors.grey),
                          ),
                        ),
                        Text(
                          DateFormat('MMM').format(date),
                          style: TextStyle(
                            fontSize: 11,
                            color: selected ? Colors.white : (open ? Colors.black54 : Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SectionTitle('Select time'),
          StreamBuilder<Set<String>>(
            stream: _bookedStream,
            builder: (context, snap) {
              if (snap.hasError) {
                return Text('Could not load slots: ${snap.error}');
              }
              if (!snap.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final booked = snap.data!;
              if (slots.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No slots available on this day.',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                );
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in slots)
                    ChoiceChip(
                      label: Text(display12(s)),
                      selected: _slot == s,
                      onSelected: booked.contains(s) ? null : (_) => setState(() => _slot = s),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 6),
          Text(
            'Greyed slots are already booked.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SectionTitle('Reason for visit'),
          TextField(
            controller: _reason,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Describe your symptoms or concern'),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: _slot == null ? 'Select a time slot' : 'Confirm booking at ${display12(_slot!)}',
            icon: Icons.event_available,
            loading: _booking,
            onPressed: _slot == null ? null : _book,
          ),
        ],
      ),
    );
  }
}
