import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/specialty.dart';

class SpecialtyService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('specialties');

  Stream<List<Specialty>> watchSpecialties() {
    return _col.snapshots().map((s) {
      final list = s.docs.map(Specialty.fromDoc).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Future<void> add(String name) async {
    await _col.add({'name': name.trim(), 'createdAt': FieldValue.serverTimestamp()});
  }

  Future<void> rename(String id, String name) async {
    await _col.doc(id).update({'name': name.trim()});
  }

  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }
}
