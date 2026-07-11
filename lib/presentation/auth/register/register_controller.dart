import 'package:flutter/material.dart';
import 'package:karirku/data/repositories/auth_repository.dart';

class RegisterController {
  // Step 1 — Data Pribadi
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Step 2 — Data Akademik
  final TextEditingController universityController = TextEditingController();
  final TextEditingController studyProgramController = TextEditingController();
  final TextEditingController semesterController = TextEditingController();
  final TextEditingController nimController = TextEditingController();

  final ValueNotifier<bool> obscurePassword = ValueNotifier(true);
  final ValueNotifier<bool> obscureConfirm = ValueNotifier(true);
  final ValueNotifier<String> selectedJenjang = ValueNotifier('S1');
  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  final AuthRepository _AuthRepository = AuthRepository();

  void togglePassword() => obscurePassword.value = !obscurePassword.value;
  void toggleConfirm() => obscureConfirm.value = !obscureConfirm.value;
  void setJenjang(String val) => selectedJenjang.value = val;

  // ─────────────────────────────────────────────────────────────────────────
  // Validasi Step 1
  // ─────────────────────────────────────────────────────────────────────────
  String? validateStep1() {
    if (firstNameController.text.trim().isEmpty)
      return 'Nama depan wajib diisi';
    if (lastNameController.text.trim().isEmpty)
      return 'Nama belakang wajib diisi';
    if (emailController.text.trim().isEmpty) return 'Email wajib diisi';
    if (!emailController.text.contains('@')) return 'Format email tidak valid';
    if (phoneController.text.trim().isEmpty) return 'Nomor HP wajib diisi';
    if (passwordController.text.length < 8) {
      return 'Password minimal 8 karakter';
    }
    if (passwordController.text != confirmPasswordController.text) {
      return 'Password dan konfirmasi tidak cocok';
    }
    return null; // null = valid
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Validasi Step 2
  // ─────────────────────────────────────────────────────────────────────────
  String? validateStep2() {
    if (universityController.text.trim().isEmpty)
      return 'Universitas wajib diisi';
    if (studyProgramController.text.trim().isEmpty)
      return 'Program studi wajib diisi';
    if (semesterController.text.trim().isEmpty) return 'Semester wajib diisi';
    if (nimController.text.trim().isEmpty) return 'NIM wajib diisi';
    return null;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // REGISTER dengan Firebase Authentication + Firestore
  // Proses:
  // 1. Validasi semua input
  // 2. Buat akun di Firebase Authentication
  // 3. Simpan data lengkap ke Firestore collection 'users'
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> register(BuildContext context) async {
    // Validasi step 2 dulu
    final error = validateStep2();
    if (error != null) {
      _showSnackbar(context, error);
      return;
    }

    // Tampilkan loading
    isLoading.value = true;

    // Panggil AuthRepository.register() → Firebase Auth + Firestore
    final result = await _AuthRepository.register(
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      password: passwordController.text,
      university: universityController.text.trim(),
      studyProgram: studyProgramController.text.trim(),
      jenjang: selectedJenjang.value,
      semester: semesterController.text.trim(),
      nim: nimController.text.trim(),
    );

    isLoading.value = false;

    if (!context.mounted) return;

    if (result.success) {
      // ✅ Register berhasil → navigasi ke dashboard
      _showSnackbar(
        context,
        'Akun berhasil dibuat! Selamat datang 🎉',
        isError: false,
      );
      Navigator.pushReplacementNamed(context, '/dashboard1');
    } else {
      // ❌ Register gagal → tampilkan pesan error dari Firebase
      _showSnackbar(context, result.errorMessage ?? 'Registrasi gagal');
    }
  }

  void goToLogin(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showSnackbar(BuildContext context, String message,
      {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    universityController.dispose();
    studyProgramController.dispose();
    semesterController.dispose();
    nimController.dispose();
    obscurePassword.dispose();
    obscureConfirm.dispose();
    selectedJenjang.dispose();
    isLoading.dispose();
  }
}
