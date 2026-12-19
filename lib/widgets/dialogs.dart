import 'package:flutter/material.dart';

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(confirmLabel)),
      ],
    ),
  );
  return result ?? false;
}

Future<String?> reasonDialog(
  BuildContext context, {
  required String title,
  required String label,
  bool mandatory = true,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _ReasonDialog(title: title, label: label, mandatory: mandatory),
  );
}

class _ReasonDialog extends StatefulWidget {
  final String title;
  final String label;
  final bool mandatory;

  const _ReasonDialog({required this.title, required this.label, required this.mandatory});

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        decoration: InputDecoration(labelText: widget.label, errorText: _error),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
        FilledButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (widget.mandatory && text.isEmpty) {
              setState(() => _error = 'This field is required');
              return;
            }
            Navigator.pop(context, text);
          },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}

class CompletionResult {
  final String diagnosis;
  final String prescription;

  const CompletionResult(this.diagnosis, this.prescription);
}

Future<CompletionResult?> completionDialog(BuildContext context) {
  return showDialog<CompletionResult>(
    context: context,
    builder: (_) => const _CompletionDialog(),
  );
}

class _CompletionDialog extends StatefulWidget {
  const _CompletionDialog();

  @override
  State<_CompletionDialog> createState() => _CompletionDialogState();
}

class _CompletionDialogState extends State<_CompletionDialog> {
  final _diagnosis = TextEditingController();
  final _prescription = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _diagnosis.dispose();
    _prescription.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Complete appointment'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _diagnosis,
              maxLines: 3,
              decoration: InputDecoration(labelText: 'Diagnosis / notes', errorText: _error),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _prescription,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Prescription (optional)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
        FilledButton(
          onPressed: () {
            final d = _diagnosis.text.trim();
            if (d.isEmpty) {
              setState(() => _error = 'Diagnosis is required');
              return;
            }
            Navigator.pop(context, CompletionResult(d, _prescription.text.trim()));
          },
          child: const Text('Mark completed'),
        ),
      ],
    );
  }
}

Future<String?> textInputDialog(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextInputDialog(title: title, label: label, initial: initial),
  );
}

class _TextInputDialog extends StatefulWidget {
  final String title;
  final String label;
  final String initial;

  const _TextInputDialog({required this.title, required this.label, required this.initial});

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: widget.label, errorText: _error),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isEmpty) {
              setState(() => _error = 'Required');
              return;
            }
            Navigator.pop(context, text);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
