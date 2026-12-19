import 'package:cloud_firestore/cloud_firestore.dart';

class Specialty {
  final String id;
  final String name;

  const Specialty({required this.id, required this.name});

  factory Specialty.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    return Specialty(id: d.id, name: (d.data()?['name'] ?? '') as String);
  }
}
