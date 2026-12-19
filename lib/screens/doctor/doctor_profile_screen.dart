import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/doctor.dart';
import '../../providers/auth_provider.dart';
import '../../services/doctor_service.dart';
import '../../services/imgbb_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

class DoctorProfileScreen extends StatefulWidget {
  const DoctorProfileScreen({super.key});

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _qualification = TextEditingController();
  final _experience = TextEditingController();
  final _bio = TextEditingController();
  final _service = DoctorService();
  late final String _uid;
  late final Stream<Doctor?> _stream;
  bool _initialized = false;
  bool _saving = false;
  String _photo = '';
  Uint8List? _pickedBytes;

  @override
  void initState() {
    super.initState();
    _uid = context.read<AuthProvider>().appUser!.uid;
    _stream = _service.watchDoctor(_uid);
  }

  @override
  void dispose() {
    _phone.dispose();
    _qualification.dispose();
    _experience.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() => _pickedBytes = bytes);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      var photo = _photo;
      if (_pickedBytes != null) {
        photo = await ImgBBService.upload(_pickedBytes!);
      }
      await _service.updateBySelf(_uid, {
        'phone': _phone.text.trim(),
        'qualification': _qualification.text.trim(),
        'experience': int.parse(_experience.text.trim()),
        'bio': _bio.text.trim(),
        'photo': photo,
      });
      if (mounted) {
        setState(() {
          _photo = photo;
          _pickedBytes = null;
        });
        showSnack(context, 'Profile updated.');
      }
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    return StreamBuilder<Doctor?>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return EmptyState(
            icon: Icons.error_outline,
            message: 'Could not load profile.\n${snap.error}',
          );
        }
        if (snap.connectionState == ConnectionState.waiting && !_initialized) {
          return const Center(child: CircularProgressIndicator());
        }
        final doctor = snap.data;
        if (doctor == null) {
          return const EmptyState(
            icon: Icons.person_off_outlined,
            message: 'Your doctor profile was not found. Contact the administrator.',
          );
        }
        if (!_initialized) {
          _initialized = true;
          _phone.text = doctor.phone;
          _qualification.text = doctor.qualification;
          _experience.text = doctor.experience.toString();
          _bio.text = doctor.bio;
          _photo = doctor.photo;
        }

        Widget avatar;
        if (_pickedBytes != null) {
          avatar = ClipOval(
            child: Image.memory(_pickedBytes!, width: 104, height: 104, fit: BoxFit.cover),
          );
        } else {
          avatar = DoctorAvatar(photo: _photo, name: doctor.name, radius: 52);
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: GestureDetector(onTap: _pickImage, child: avatar)),
                TextButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Change photo'),
                ),
                if (!AppConfig.imgbbConfigured)
                  Text(
                    'imgbb API key missing. Set it in lib/config/app_config.dart to upload photos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.orange.shade800, fontSize: 12),
                  ),
                const SizedBox(height: 8),
                Text(
                  drName(doctor.name),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                Text(
                  '${doctor.specialty}  |  ${doctor.email}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                Text(
                  'Consultation fee: ${formatFee(doctor.fee)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: requiredField,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _qualification,
                  decoration: const InputDecoration(
                    labelText: 'Qualification',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  validator: requiredField,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _experience,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Experience (years)',
                    prefixIcon: Icon(Icons.work_outline),
                  ),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    if (n == null || n < 0 || n > 70) return 'Enter a valid number';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _bio,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'About you'),
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: 'Save changes', onPressed: _save, loading: _saving),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: auth.logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
