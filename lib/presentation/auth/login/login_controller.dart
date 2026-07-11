import 'package:flutter/material.dart';
import 'package:karirku/data/repositories/auth_repository.dart';

class LoginController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final ValueNotifier<bool> obscureNotifier = ValueNotifier(true);
  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  final AuthRepository _AuthRepository = AuthRepository();

  void togglePasswordVisibility() {
    obscureNotifier.value = !obscureNotifier.value;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LOGIN dengan Firebase Authentication
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> login(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    // Validasi input kosong
    if (email.isEmpty || password.isEmpty) {
      _showSnackbar(context, 'Harap isi email dan password');
      return;
    }

    // Tampilkan loading indicator
    isLoading.value = true;

    // Panggil AuthRepository.login() → Firebase Authentication
    final result = await _AuthRepository.login(
      email: email,
      password: password,
    );

    isLoading.value = false;

    if (!context.mounted) return;

    if (result.success) {
      // ✅ Login berhasil → navigasi ke dashboard
      _showSnackbar(
        context,
        'Selamat datang, ${result.user?.firstName ?? ''}!',
        isError: false,
      );
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // ❌ Login gagal → tampilkan pesan error dari Firebase
      _showSnackbar(context, result.errorMessage ?? 'Login gagal');
    }
  }

  void goToRegister(BuildContext context) {
    Navigator.pushNamed(context, '/register');
  }

  void goToForgotPassword(BuildContext context) {
    Navigator.pushNamed(context, '/forgotpassword');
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
    emailController.dispose();
    passwordController.dispose();
    obscureNotifier.dispose();
    isLoading.dispose();
  }
}
