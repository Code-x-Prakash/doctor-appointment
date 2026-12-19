import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../utils/helpers.dart';
import '../../utils/time_utils.dart';
import '../../widgets/common.dart';

class AdminPatientsScreen extends StatefulWidget {
  const AdminPatientsScreen({super.key});

  @override
  State<AdminPatientsScreen> createState() => _AdminPatientsScreenState();
}

class _AdminPatientsScreenState extends State<AdminPatientsScreen> {
  late final Stream<List<AppUser>> _stream;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _stream = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: UserRole.patient)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => AppUser.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Future<void> _toggle(AppUser u, bool value) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(u.uid).update({'isActive': value});
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    }
  }

  void _showDetails(AppUser u) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(u.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InfoRow(icon: Icons.email_outlined, text: u.email),
            InfoRow(icon: Icons.phone_outlined, text: u.phone),
            InfoRow(icon: Icons.cake_outlined, text: '${u.age} years, ${u.gender}'),
            InfoRow(icon: Icons.location_on_outlined, text: u.address),
            InfoRow(icon: Icons.calendar_month_outlined, text: 'Joined ${displayDate(u.createdAt)}'),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search patients',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<AppUser>>(
            stream: _stream,
            builder: (context, snap) {
              if (snap.hasError) {
                return EmptyState(
                  icon: Icons.error_outline,
                  message: 'Could not load patients.\n${snap.error}',
                );
              }
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());

              final q = _search.trim().toLowerCase();
              final list = snap.data!
                  .where((u) =>
                      q.isEmpty ||
                      u.name.toLowerCase().contains(q) ||
                      u.email.toLowerCase().contains(q) ||
                      u.phone.contains(q))
                  .toList();
              if (list.isEmpty) {
                return const EmptyState(icon: Icons.people_outline, message: 'No patients found.');
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final u = list[i];
                  return Card(
                    child: ListTile(
                      onTap: () => _showDetails(u),
                      leading: CircleAvatar(
                        child: Text(u.name.isEmpty ? '?' : u.name[0].toUpperCase()),
                      ),
                      title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${u.email}\n${u.phone}'),
                      isThreeLine: true,
                      trailing: Switch(value: u.isActive, onChanged: (v) => _toggle(u, v)),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
