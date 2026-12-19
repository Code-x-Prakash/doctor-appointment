import 'package:flutter/material.dart';
import '../../models/specialty.dart';
import '../../services/specialty_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../../widgets/dialogs.dart';

class AdminSpecialtiesScreen extends StatefulWidget {
  const AdminSpecialtiesScreen({super.key});

  @override
  State<AdminSpecialtiesScreen> createState() => _AdminSpecialtiesScreenState();
}

class _AdminSpecialtiesScreenState extends State<AdminSpecialtiesScreen> {
  final _service = SpecialtyService();
  late final Stream<List<Specialty>> _stream;
  List<Specialty> _current = [];

  @override
  void initState() {
    super.initState();
    _stream = _service.watchSpecialties();
  }

  bool _exists(String name, {String? exceptId}) {
    return _current.any(
      (s) => s.id != exceptId && s.name.toLowerCase() == name.trim().toLowerCase(),
    );
  }

  Future<void> _add() async {
    final name = await textInputDialog(context, title: 'New specialty', label: 'Specialty name');
    if (name == null) return;
    if (_exists(name)) {
      if (mounted) showSnack(context, 'That specialty already exists.', error: true);
      return;
    }
    try {
      await _service.add(name);
      if (mounted) showSnack(context, 'Specialty added.');
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    }
  }

  Future<void> _rename(Specialty s) async {
    final name = await textInputDialog(
      context,
      title: 'Rename specialty',
      label: 'Specialty name',
      initial: s.name,
    );
    if (name == null) return;
    if (_exists(name, exceptId: s.id)) {
      if (mounted) showSnack(context, 'That specialty already exists.', error: true);
      return;
    }
    try {
      await _service.rename(s.id, name);
      if (mounted) showSnack(context, 'Specialty renamed.');
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    }
  }

  Future<void> _delete(Specialty s) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete specialty?',
      message: '"${s.name}" will be removed from the list. Existing doctors keep their specialty label.',
      confirmLabel: 'Delete',
    );
    if (!ok) return;
    try {
      await _service.delete(s.id);
      if (mounted) showSnack(context, 'Specialty deleted.');
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Add specialty'),
      ),
      body: StreamBuilder<List<Specialty>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.error_outline,
              message: 'Could not load specialties.\n${snap.error}',
            );
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          _current = list;
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.category_outlined,
              message: 'No specialties yet. Add the first one to start creating doctors.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final s = list[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.local_hospital_outlined),
                  title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Rename',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _rename(s),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                        onPressed: () => _delete(s),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
