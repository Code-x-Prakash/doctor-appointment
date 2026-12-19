import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../services/appointment_service.dart';
import '../utils/helpers.dart';
import 'common.dart';
import 'dialogs.dart';

class AppointmentActions extends StatefulWidget {
  final Appointment appointment;
  final String perspective;

  const AppointmentActions({super.key, required this.appointment, required this.perspective});

  @override
  State<AppointmentActions> createState() => _AppointmentActionsState();
}

class _AppointmentActionsState extends State<AppointmentActions> {
  final _service = AppointmentService();
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) showSnack(context, success);
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    await _run(() => _service.confirm(widget.appointment), 'Appointment confirmed.');
  }

  Future<void> _reject() async {
    final reason = await reasonDialog(
      context,
      title: 'Reject appointment',
      label: 'Reason for rejection',
    );
    if (reason == null) return;
    await _run(
      () => _service.close(widget.appointment, AppointmentStatus.rejected, reason),
      'Appointment rejected.',
    );
  }

  Future<void> _complete() async {
    final result = await completionDialog(context);
    if (result == null) return;
    await _run(
      () => _service.complete(
        widget.appointment,
        diagnosis: result.diagnosis,
        prescription: result.prescription,
      ),
      'Appointment marked as completed.',
    );
  }

  Future<void> _cancel() async {
    final isPatient = widget.perspective == Perspective.patient;
    final reason = await reasonDialog(
      context,
      title: 'Cancel appointment',
      label: isPatient ? 'Reason (optional)' : 'Reason for cancellation',
      mandatory: !isPatient,
    );
    if (reason == null) return;

    String note;
    switch (widget.perspective) {
      case Perspective.patient:
        note = reason.isEmpty ? 'Cancelled by patient.' : 'Cancelled by patient: $reason';
        break;
      case Perspective.doctor:
        note = 'Cancelled by doctor: $reason';
        break;
      default:
        note = 'Cancelled by administrator: $reason';
    }

    await _run(
      () => _service.close(widget.appointment, AppointmentStatus.cancelled, note),
      'Appointment cancelled.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.appointment;
    if (!a.isOpen) return const SizedBox.shrink();

    final p = widget.perspective;
    final buttons = <Widget>[];

    if (p == Perspective.doctor && a.status == AppointmentStatus.pending) {
      buttons.add(FilledButton.icon(
        onPressed: _busy ? null : _confirm,
        icon: const Icon(Icons.check, size: 18),
        label: const Text('Confirm'),
      ));
      buttons.add(OutlinedButton.icon(
        onPressed: _busy ? null : _reject,
        icon: const Icon(Icons.close, size: 18),
        label: const Text('Reject'),
      ));
    } else if (p == Perspective.doctor && a.status == AppointmentStatus.confirmed) {
      buttons.add(FilledButton.icon(
        onPressed: _busy ? null : _complete,
        icon: const Icon(Icons.task_alt, size: 18),
        label: const Text('Complete'),
      ));
      buttons.add(OutlinedButton.icon(
        onPressed: _busy ? null : _cancel,
        icon: const Icon(Icons.event_busy, size: 18),
        label: const Text('Cancel'),
      ));
    } else if (p != Perspective.doctor) {
      buttons.add(OutlinedButton.icon(
        onPressed: _busy ? null : _cancel,
        icon: const Icon(Icons.event_busy, size: 18),
        label: const Text('Cancel appointment'),
        style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
      ));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(spacing: 8, runSpacing: 8, children: buttons),
    );
  }
}
