import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';
import 'package:karirku/data/repositories/auth_repository.dart';

/// Form untuk mengubah data profil user (nama, kontak, & data akademik).
/// Perubahan disimpan langsung ke Firestore collection 'users'.
class EditProfileScreen extends StatefulWidget {
  final UserModel user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _universityCtrl;
  late final TextEditingController _studyProgramCtrl;
  late final TextEditingController _semesterCtrl;
  late final TextEditingController _nimCtrl;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _firstNameCtrl = TextEditingController(text: u.firstName);
    _lastNameCtrl = TextEditingController(text: u.lastName);
    _phoneCtrl = TextEditingController(text: u.phone);
    _universityCtrl = TextEditingController(text: u.university);
    _studyProgramCtrl = TextEditingController(text: u.studyProgram);
    _semesterCtrl = TextEditingController(text: u.semester);
    _nimCtrl = TextEditingController(text: u.nim);
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _universityCtrl.dispose();
    _studyProgramCtrl.dispose();
    _semesterCtrl.dispose();
    _nimCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid)
          .update({
        'firstName': _firstNameCtrl.text.trim(),
        'lastName': _lastNameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'university': _universityCtrl.text.trim(),
        'studyProgram': _studyProgramCtrl.text.trim(),
        'semester': _semesterCtrl.text.trim(),
        'nim': _nimCtrl.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Gagal menyimpan perubahan. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Edit Profil',
            style: TextStyle(color: AppColors.textDark)),
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.padding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _field('Nama Depan', _firstNameCtrl),
              const SizedBox(height: AppDimens.spacing),
              _field('Nama Belakang', _lastNameCtrl),
              const SizedBox(height: AppDimens.spacing),
              _field('No. HP', _phoneCtrl, keyboardType: TextInputType.phone),
              const SizedBox(height: AppDimens.spacing),
              _field('Universitas', _universityCtrl),
              const SizedBox(height: AppDimens.spacing),
              _field('Program Studi', _studyProgramCtrl),
              const SizedBox(height: AppDimens.spacing),
              _field('Semester', _semesterCtrl,
                  keyboardType: TextInputType.number),
              const SizedBox(height: AppDimens.spacing),
              _field('NIM', _nimCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: AppDimens.buttonHeight,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text('Simpan', style: AppTypography.buttontitle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null,
          style: AppTypography.inputText,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.inputBg,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radius),
              borderSide: const BorderSide(color: AppColors.inputBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radius),
              borderSide: const BorderSide(color: AppColors.inputBorderFocused),
            ),
          ),
        ),
      ],
    );
  }
}
