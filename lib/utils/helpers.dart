import 'package:firebase_auth/firebase_auth.dart';
import '../config/app_config.dart';

String authErrorMessage(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return 'Invalid email or password.';
    case 'email-already-in-use':
      return 'An account already exists for that email.';
    case 'weak-password':
      return 'Password must be at least 6 characters.';
    case 'invalid-email':
      return 'Please enter a valid email address.';
    case 'network-request-failed':
      return 'No internet connection.';
    case 'too-many-requests':
      return 'Too many attempts. Please try again later.';
    default:
      return e.message ?? 'Authentication failed.';
  }
}

String cleanError(Object e) => e.toString().replaceFirst('Exception: ', '');

String formatFee(double v) {
  final text = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  return '${AppConfig.currencySymbol}$text';
}

String drName(String name) {
  final n = name.trim();
  final lower = n.toLowerCase();
  if (lower.startsWith('dr.') || lower.startsWith('dr ')) return n;
  return 'Dr. $n';
}

String? requiredField(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
