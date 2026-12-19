import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/app_config.dart';
import '../../models/doctor.dart';
import '../../models/specialty.dart';
import '../../services/doctor_service.dart';
import '../../services/imgbb_service.dart';
import '../../services/specialty_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

class DoctorFormScreen extends StatefulWidget {
  final Doctor? doctor;
  const DoctorFormScreen({super.key, this.doctor});

  @override
  State<DoctorFormScreen> createState() => _DoctorFormScreenState();
}

class _DoctorFormScreenState extends State<DoctorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = DoctorService();
  late final Stream<List<Specialty>> _specialties;
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _password;
  late final TextEditingController _phone;
  late final TextEditingController _qualification;
  late final TextEditingController _experience;
  late final TextEditingController _fee;
  late final TextEditingController _bio;
  String _specialty = '';
  String _photo = '';
  Uint8List? _pickedBytes;
  bool _saving = false;
  bool _obscure = true;

  bool get _isEdit => widget.doctor != null;

  @override
  void initState() {
    super.initState();
    final d = widget.doctor;
    _specialties = SpecialtyService().watchSpecialties();
    _name = TextEditingController(text: d?.name ?? '');
    _email = TextEditingController(text: d?.email ?? '');
    _password = TextEditingController();
    _phone = TextEditingController(text: d?.phone ?? '');
    _qualification = TextEditingController(text: d?.qualification ?? '');
    _experience = TextEditingController(text: d != null ? d.experience.toString() : '');
    _fee = TextEditingController(text: d != null ? d.fee.toString() : '');
    _bio = TextEditingController(text: d?.bio ?? '');
    _specialty = d?.specialty ?? '';
    _photo = d?.photo ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _qualification.dispose();
    _experience.dispose();
    _fee.dispose();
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
    if (_specialty.isEmpty) {
      showSnack(context, 'Please select a specialty.', error: true);
      return;
    }

    setState(() => _saving = true);
    try {
      var photo = _photo;
      if (_pickedBytes != null) {
        photo = await ImgBBService.upload(_pickedBytes!);
      }
      final experience = int.parse(_experience.text.trim());
      final fee = double.parse(_fee.text.trim());

      if (_isEdit) {
        await _service.updateByAdmin(widget.doctor!.id, {
          'name': _name.text.trim(),
          'phone': _phone.text.trim(),
          'specialty': _specialty,
          'qualification': _qualification.text.trim(),
          'experience': experience,
          'fee': fee,
          'bio': _bio.text.trim(),
          'photo': photo,
        });
      } else {
        await _service.createDoctor(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text.trim(),
          phone: _phone.text.trim(),
          specialty: _specialty,
          qualification: _qualification.text.trim(),
          experience: experience,
          fee: fee,
          bio: _bio.text.trim(),
          photo: photo,
        );
      }

      if (!mounted) return;
      showSnack(context, _isEdit ? 'Doctor updated.' : 'Doctor account created.');
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      if (mounted) showSnack(context, authErrorMessage(e), error: true);
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget avatar;
    if (_pickedBytes != null) {
      avatar = ClipOval(
        child: Image.memory(_pickedBytes!, width: 96, height: 96, fit: BoxFit.cover),
      );
    } else {
      avatar = DoctorAvatar(
        photo: _photo,
        name: _name.text.isEmpty ? 'Doctor' : _name.text,
        radius: 48,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Doctor' : 'Add Doctor')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: GestureDetector(onTap: _pickImage, child: avatar)),
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose photo (optional)'),
              ),
              if (!AppConfig.imgbbConfigured)
                Text(
                  'imgbb API key missing. Set it in lib/config/app_config.dart to upload photos.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.orange.shade800, fontSize: 12),
                ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: requiredField,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                enabled: !_isEdit,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Login email'),
                validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
              ),
              if (!_isEdit) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Temporary password',
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
                ),
              ],
              const SizedBox(height: 14),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                validator: requiredField,
              ),
              const SizedBox(height: 14),
              StreamBuilder<List<Specialty>>(
                stream: _specialties,
                builder: (context, snap) {
                  final names = (snap.data ?? []).map((s) => s.name).toList();
                  if (_specialty.isNotEmpty && !names.contains(_specialty)) {
                    names.add(_specialty);
                  }
                  if (names.isEmpty) {
                    return Text(
                      'No specialties exist yet. Add some under the Specialties tab first.',
                      style: TextStyle(color: Colors.orange.shade800),
                    );
                  }
                  return DropdownButtonFormField<String>(
                    value: _specialty.isEmpty ? null : _specialty,
                    decoration: const InputDecoration(labelText: 'Specialty'),
                    items: [
                      for (final n in names) DropdownMenuItem(value: n, child: Text(n)),
                    ],
                    onChanged: (v) => setState(() => _specialty = v ?? ''),
                  );
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _qualification,
                decoration: const InputDecoration(labelText: 'Qualification'),
                validator: requiredField,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _experience,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Experience (years)'),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null || n < 0 || n > 70) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _fee,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: 'Fee (${AppConfig.currencySymbol})'),
                      validator: (v) {
                        final n = double.tryParse((v ?? '').trim());
                        if (n == null || n < 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _bio,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'About the doctor'),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: _isEdit ? 'Save changes' : 'Create doctor account',
                icon: Icons.save_outlined,
                onPressed: _save,
                loading: _saving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
