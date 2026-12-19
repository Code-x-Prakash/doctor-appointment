import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/doctor.dart';
import '../../providers/auth_provider.dart';
import '../../services/doctor_service.dart';
import '../../utils/helpers.dart';
import '../../utils/time_utils.dart';
import '../../widgets/common.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const _slotOptions = [15, 20, 30, 45, 60];

  final _service = DoctorService();
  late final String _uid;
  late final Stream<Doctor?> _stream;
  bool _initialized = false;
  bool _saving = false;
  bool _accepting = true;
  int _slotMinutes = 30;
  Map<String, DaySchedule> _schedule = Doctor.defaultSchedule();

  @override
  void initState() {
    super.initState();
    _uid = context.read<AuthProvider>().appUser!.uid;
    _stream = _service.watchDoctor(_uid);
  }

  String _format(TimeOfDay t) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pickTime(String dayKey, bool isStart) async {
    final current = _schedule[dayKey]!;
    final text = isStart ? current.start : current.end;
    final minutes = minutesOf(text);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null) return;
    setState(() {
      _schedule[dayKey] = isStart
          ? current.copyWith(start: _format(picked))
          : current.copyWith(end: _format(picked));
    });
  }

  Future<void> _save() async {
    for (var i = 1; i <= 7; i++) {
      final day = _schedule['$i']!;
      if (day.enabled && minutesOf(day.end) - minutesOf(day.start) < _slotMinutes) {
        showSnack(
          context,
          '${weekdayNames[i - 1]}: the working period must be at least one slot long.',
          error: true,
        );
        return;
      }
    }
    setState(() => _saving = true);
    try {
      await _service.updateBySelf(_uid, {
        'slotMinutes': _slotMinutes,
        'acceptingAppointments': _accepting,
        'schedule': Doctor.scheduleToMap(_schedule),
      });
      if (mounted) showSnack(context, 'Schedule saved.');
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Doctor?>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return EmptyState(
            icon: Icons.error_outline,
            message: 'Could not load schedule.\n${snap.error}',
          );
        }
        if (snap.connectionState == ConnectionState.waiting && !_initialized) {
          return const Center(child: CircularProgressIndicator());
        }
        final doctor = snap.data;
        if (doctor == null) {
          return const EmptyState(
            icon: Icons.person_off_outlined,
            message: 'Your doctor profile was not found. Contact the administrator.',
          );
        }
        if (!_initialized) {
          _initialized = true;
          _accepting = doctor.acceptingAppointments;
          _slotMinutes = _slotOptions.contains(doctor.slotMinutes) ? doctor.slotMinutes : 30;
          _schedule = Map<String, DaySchedule>.from(doctor.schedule);
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: SwitchListTile(
                title: const Text('Accepting new appointments'),
                subtitle: const Text('Turn off to pause all new bookings'),
                value: _accepting,
                onChanged: (v) => setState(() => _accepting = v),
              ),
            ),
            const SectionTitle('Appointment length'),
            Wrap(
              spacing: 8,
              children: [
                for (final m in _slotOptions)
                  ChoiceChip(
                    label: Text('$m min'),
                    selected: _slotMinutes == m,
                    onSelected: (_) => setState(() => _slotMinutes = m),
                  ),
              ],
            ),
            const SectionTitle('Weekly working hours'),
            for (var i = 1; i <= 7; i++) _dayCard(i),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Save schedule',
              icon: Icons.save_outlined,
              onPressed: _save,
              loading: _saving,
            ),
          ],
        );
      },
    );
  }

  Widget _dayCard(int i) {
    final key = '$i';
    final day = _schedule[key]!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Switch(
              value: day.enabled,
              onChanged: (v) => setState(() => _schedule[key] = day.copyWith(enabled: v)),
            ),
            SizedBox(
              width: 92,
              child: Text(weekdayNames[i - 1], style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Expanded(
              child: day.enabled
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => _pickTime(key, true),
                          child: Text(display12(day.start)),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: Text('to'),
                        ),
                        OutlinedButton(
                          onPressed: () => _pickTime(key, false),
                          child: Text(display12(day.end)),
                        ),
                      ],
                    )
                  : Align(
                      alignment: Alignment.centerRight,
                      child: Text('Closed', style: TextStyle(color: Colors.grey.shade600)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
