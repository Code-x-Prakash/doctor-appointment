import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/time_utils.dart';

class Perspective {
  static const patient = 'patient';
  static const doctor = 'doctor';
  static const admin = 'admin';
}

class AppointmentStatus {
  static const pending = 'PENDING';
  static const confirmed = 'CONFIRMED';
  static const completed = 'COMPLETED';
  static const cancelled = 'CANCELLED';
  static const rejected = 'REJECTED';

  static const all = [pending, confirmed, completed, cancelled, rejected];

  static String label(String s) {
    switch (s) {
      case pending:
        return 'Pending';
      case confirmed:
        return 'Confirmed';
      case completed:
        return 'Completed';
      case cancelled:
        return 'Cancelled';
      case rejected:
        return 'Rejected';
      default:
        return s;
    }
  }

  static bool isOpen(String s) => s == pending || s == confirmed;
}

class Appointment {
  final String id;
  final String patientId;
  final String patientName;
  final String patientPhone;
  final String doctorId;
  final String doctorName;
  final String specialty;
  final double fee;
  final String date;
  final String startTime;
  final String endTime;
  final DateTime startAt;
  final String reason;
  final String status;
  final String statusNote;
  final String diagnosis;
  final String prescription;
  final DateTime createdAt;

  const Appointment({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientPhone,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.fee,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.startAt,
    required this.reason,
    required this.status,
    required this.statusNote,
    required this.diagnosis,
    required this.prescription,
    required this.createdAt,
  });

  bool get isOpen => AppointmentStatus.isOpen(status);

  DateTime get endAt => combineDateTime(startAt, endTime);

  bool get isUpcoming => isOpen && endAt.isAfter(DateTime.now());

  String get shortId => id.length > 6 ? id.substring(id.length - 6).toUpperCase() : id.toUpperCase();

  factory Appointment.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? <String, dynamic>{};
    return Appointment(
      id: d.id,
      patientId: (m['patientId'] ?? '') as String,
      patientName: (m['patientName'] ?? '') as String,
      patientPhone: (m['patientPhone'] ?? '') as String,
      doctorId: (m['doctorId'] ?? '') as String,
      doctorName: (m['doctorName'] ?? '') as String,
      specialty: (m['specialty'] ?? '') as String,
      fee: (m['fee'] as num?)?.toDouble() ?? 0,
      date: (m['date'] ?? '') as String,
      startTime: (m['startTime'] ?? '00:00') as String,
      endTime: (m['endTime'] ?? '00:00') as String,
      startAt: (m['startAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reason: (m['reason'] ?? '') as String,
      status: (m['status'] ?? AppointmentStatus.pending) as String,
      statusNote: (m['statusNote'] ?? '') as String,
      diagnosis: (m['diagnosis'] ?? '') as String,
      prescription: (m['prescription'] ?? '') as String,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
