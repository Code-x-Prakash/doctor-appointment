import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/app_user.dart';
import '../models/doctor.dart';

class DoctorService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _doctors => _db.collection('doctors');

  Stream<List<Doctor>> watchDoctors() {
    return _doctors.snapshots().map((s) {
      final list = s.docs.map(Doctor.fromDoc).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Stream<Doctor?> watchDoctor(String id) {
    return _doctors.doc(id).snapshots().map((d) => d.exists ? Doctor.fromDoc(d) : null);
  }

  Future<void> createDoctor({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String specialty,
    required String qualification,
    required int experience,
    required double fee,
    required String bio,
    required String photo,
  }) async {
    final existing = Firebase.apps.where((a) => a.name == 'secondary').toList();
    final FirebaseApp app = existing.isNotEmpty
        ? existing.first
        : await Firebase.initializeApp(name: 'secondary', options: Firebase.app().options);
    final secondaryAuth = FirebaseAuth.instanceFor(app: app);

    final cred = await secondaryAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;

    try {
      final batch = _db.batch();
      batch.set(_db.collection('users').doc(uid), {
        'name': name,
        'email': email,
        'phone': phone,
        'role': UserRole.doctor,
        'isActive': true,
        'age': 0,
        'gender': '',
        'address': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.set(_doctors.doc(uid), {
        'name': name,
        'email': email,
        'phone': phone,
        'specialty': specialty,
        'qualification': qualification,
        'experience': experience,
        'fee': fee,
        'bio': bio,
        'photo': photo,
        'isActive': true,
        'acceptingAppointments': true,
        'slotMinutes': 30,
        'schedule': Doctor.scheduleToMap(Doctor.defaultSchedule()),
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } catch (e) {
      await cred.user?.delete();
      rethrow;
    } finally {
      await secondaryAuth.signOut();
    }
  }

  Future<void> updateByAdmin(String id, Map<String, dynamic> data) async {
    final batch = _db.batch();
    batch.update(_doctors.doc(id), data);
    final userUpdate = <String, dynamic>{};
    if (data.containsKey('name')) userUpdate['name'] = data['name'];
    if (data.containsKey('phone')) userUpdate['phone'] = data['phone'];
    if (userUpdate.isNotEmpty) {
      batch.update(_db.collection('users').doc(id), userUpdate);
    }
    await batch.commit();
  }

  Future<void> updateBySelf(String id, Map<String, dynamic> data) async {
    await _doctors.doc(id).update(data);
  }

  Future<void> setActive(String id, bool value) async {
    final batch = _db.batch();
    batch.update(_doctors.doc(id), {'isActive': value});
    batch.update(_db.collection('users').doc(id), {'isActive': value});
    await batch.commit();
  }
}
