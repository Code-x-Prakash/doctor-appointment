import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../providers/auth_provider.dart';
import 'admin/admin_shell.dart';
import 'auth/login_screen.dart';
import 'doctor/doctor_shell.dart';
import 'patient/patient_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.initializing) return const _SplashView();
    if (auth.firebaseUser == null) return const LoginScreen();

    final user = auth.appUser;
    if (user == null) {
      return _MessageView(
        message: 'Loading your profile...',
        showProgress: true,
        onSignOut: auth.logout,
      );
    }
    if (!user.isActive) {
      return _MessageView(
        message: 'Your account has been deactivated. Please contact the administrator.',
        showProgress: false,
        onSignOut: auth.logout,
      );
    }
    if (user.isAdmin) return const AdminShell();
    if (user.isDoctor) return const DoctorShell();
    return const PatientShell();
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_hospital, size: 80, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              AppConfig.appName,
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  final String message;
  final bool showProgress;
  final VoidCallback onSignOut;

  const _MessageView({
    required this.message,
    required this.showProgress,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showProgress) const CircularProgressIndicator() else const Icon(Icons.block, size: 56),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(onPressed: onSignOut, child: const Text('Sign out')),
            ],
          ),
        ),
      ),
    );
  }
}
