import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Platform not supported.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCBgiWMPDuFVFncRXOqU91F4Bz-vAhyobw',
    appId: '1:355444050323:web:d5e80f624045783a1a8066',
    messagingSenderId: '355444050323',
    projectId: 'doctor-appointment-18p',
    authDomain: 'doctor-appointment-18p.firebaseapp.com',
    storageBucket: 'doctor-appointment-18p.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBlEE3ZvYB1guZ8-sYkmhHPA_N67bAEfKQ',
    appId: '1:355444050323:android:0e48da2ec498e1cc1a8066',
    messagingSenderId: '355444050323',
    projectId: 'doctor-appointment-18p',
    storageBucket: 'doctor-appointment-18p.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    iosBundleId: 'com.example.doctorAppointment',
  );
}
