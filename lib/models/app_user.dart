import 'package:cloud_firestore/cloud_firestore.dart';

class UserRole {
  static const admin = 'admin';
  static const doctor = 'doctor';
  static const patient = 'patient';
}

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role;
  final bool isActive;
  final int age;
  final String gender;
  final String address;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.isActive,
    required this.age,
    required this.gender,
    required this.address,
    required this.createdAt,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isDoctor => role == UserRole.doctor;
  bool get isPatient => role == UserRole.patient;

  factory AppUser.fromMap(Map<String, dynamic> m, String uid) {
    return AppUser(
      uid: uid,
      name: (m['name'] ?? '') as String,
      email: (m['email'] ?? '') as String,
      phone: (m['phone'] ?? '') as String,
      role: (m['role'] ?? UserRole.patient) as String,
      isActive: (m['isActive'] ?? true) as bool,
      age: (m['age'] as num?)?.toInt() ?? 0,
      gender: (m['gender'] ?? '') as String,
      address: (m['address'] ?? '') as String,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
