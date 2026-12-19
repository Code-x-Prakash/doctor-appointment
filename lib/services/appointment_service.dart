import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/appointment.dart';
import '../models/doctor.dart';
import '../utils/time_utils.dart';

class AppointmentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _appointments => _db.collection('appointments');
  CollectionReference<Map<String, dynamic>> get _slots => _db.collection('bookedSlots');

  String slotId(String doctorId, String date, String startTime) {
    return '${doctorId}_${date}_${startTime.replaceAll(':', '')}';
  }

  List<Appointment> _sorted(QuerySnapshot<Map<String, dynamic>> s) {
    final list = s.docs.map(Appointment.fromDoc).toList();
    list.sort((a, b) => a.startAt.compareTo(b.startAt));
    return list;
  }

  Stream<List<Appointment>> watchForPatient(String uid) {
    return _appointments.where('patientId', isEqualTo: uid).snapshots().map(_sorted);
  }

  Stream<List<Appointment>> watchForDoctor(String uid) {
    return _appointments.where('doctorId', isEqualTo: uid).snapshots().map(_sorted);
  }

  Stream<List<Appointment>> watchAll() {
    return _appointments.snapshots().map(_sorted);
  }

  Stream<Appointment?> watchOne(String id) {
    return _appointments.doc(id).snapshots().map((d) => d.exists ? Appointment.fromDoc(d) : null);
  }

  Stream<Set<String>> watchBookedTimes(String doctorId, String date) {
    return _slots
        .where('doctorId', isEqualTo: doctorId)
        .where('date', isEqualTo: date)
        .snapshots()
        .map((s) => s.docs.map((d) => (d.data()['startTime'] ?? '') as String).toSet());
  }

  Future<void> book({
    required AppUser patient,
    required Doctor doctor,
    required DateTime date,
    required String startTime,
    required String reason,
  }) async {
    final startAt = combineDateTime(date, startTime);
    if (!startAt.isAfter(DateTime.now())) {
      throw Exception('That time has already passed. Please choose a later slot.');
    }
    if (!doctor.acceptingAppointments || !doctor.isActive) {
      throw Exception('This doctor is not accepting appointments right now.');
    }

    final key = dateKey(date);
    final endTime = hhmmOf(minutesOf(startTime) + doctor.slotMinutes);
    final appointmentRef = _appointments.doc();
    final slotRef = _slots.doc(slotId(doctor.id, key, startTime));

    final batch = _db.batch();
    batch.set(slotRef, {
      'doctorId': doctor.id,
      'patientId': patient.uid,
      'appointmentId': appointmentRef.id,
      'date': key,
      'startTime': startTime,
    });
    batch.set(appointmentRef, {
      'patientId': patient.uid,
      'patientName': patient.name,
      'patientPhone': patient.phone,
      'doctorId': doctor.id,
      'doctorName': doctor.name,
      'specialty': doctor.specialty,
      'fee': doctor.fee,
      'date': key,
      'startTime': startTime,
      'endTime': endTime,
      'startAt': Timestamp.fromDate(startAt),
      'reason': reason,
      'status': AppointmentStatus.pending,
      'statusNote': '',
      'diagnosis': '',
      'prescription': '',
      'createdAt': FieldValue.serverTimestamp(),
    });

    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('This time slot was just booked by someone else. Please choose another slot.');
      }
      rethrow;
    }
  }

  Future<void> confirm(Appointment a) async {
    await _appointments.doc(a.id).update({'status': AppointmentStatus.confirmed});
  }

  Future<void> close(Appointment a, String status, String note) async {
    final batch = _db.batch();
    batch.update(_appointments.doc(a.id), {'status': status, 'statusNote': note});
    batch.delete(_slots.doc(slotId(a.doctorId, a.date, a.startTime)));
    await batch.commit();
  }

  Future<void> complete(Appointment a, {required String diagnosis, required String prescription}) async {
    await _appointments.doc(a.id).update({
      'status': AppointmentStatus.completed,
      'diagnosis': diagnosis,
      'prescription': prescription,
    });
  }
}
