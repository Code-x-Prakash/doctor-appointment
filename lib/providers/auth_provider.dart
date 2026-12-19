import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;

  User? firebaseUser;
  AppUser? appUser;
  bool initializing = true;

  AuthProvider() {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  void _onAuthChanged(User? user) {
    firebaseUser = user;
    _userSub?.cancel();
    _userSub = null;

    if (user == null) {
      appUser = null;
      initializing = false;
      notifyListeners();
      return;
    }

    _userSub = _db.collection('users').doc(user.uid).snapshots().listen(
      (doc) {
        appUser = doc.exists ? AppUser.fromMap(doc.data()!, doc.id) : null;
        initializing = false;
        notifyListeners();
      },
      onError: (_) {
        initializing = false;
        notifyListeners();
      },
    );
  }

  Future<void> registerPatient({
    required String name,
    required String email,
    required String password,
    required String phone,
    required int age,
    required String gender,
    required String address,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    try {
      await _db.collection('users').doc(cred.user!.uid).set({
        'name': name,
        'email': email,
        'phone': phone,
        'role': UserRole.patient,
        'isActive': true,
        'age': age,
        'gender': gender,
        'address': address,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      await cred.user?.delete();
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logout() => _auth.signOut();

  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email);

  Future<void> updateProfile({
    required String name,
    required String phone,
    required int age,
    required String gender,
    required String address,
  }) async {
    final uid = firebaseUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({
      'name': name,
      'phone': phone,
      'age': age,
      'gender': gender,
      'address': address,
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
