import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'login_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LoginController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Stack(
        children: [
          // ── Gradient header background ──────────────────────────
          Column(
            children: [
              _buildHeader(context),
              Expanded(child: Container(color: AppColors.scaffoldBg)),
            ],
          ),

          // ── Scrollable: white card mengapung di atas header ─────
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Spacer setinggi header dikurangi overlap card
                  const SizedBox(height: 230),

                  // ── White card ──────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.10),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
                      child: _buildForm(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Header gradient blue
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 80),
          child: Column(
            children: [
              Text(
                'LOGIN',
                style: AppTypography.labelWhite.copyWith(
                  letterSpacing: 2,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 20),
              Image.asset(
                "assets/icons/logo1.png", // 🔥 GANTI SENDIRI
                width: 72,
                height: 72,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 10),
              Text('Halo, Selamat Datang! 👋', style: AppTypography.heading2),
              const SizedBox(height: 6),
              Text(
                'Masuk untuk melanjutkan perjalananmu',
                style: AppTypography.subtitle1,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Form (di dalam white card)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Email ────────────────────────────────────────────────────
        Text('EMAIL', style: AppTypography.label),
        const SizedBox(height: 8),
        _InputField(
          controller: _controller.emailController,
          hintText: 'budi.santoso@gmail.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),

        // ── Password ─────────────────────────────────────────────────
        Text('PASSWORD', style: AppTypography.label),
        const SizedBox(height: 8),
        ValueListenableBuilder<bool>(
          valueListenable: _controller.obscureNotifier,
          builder: (_, obscure, __) {
            return _InputField(
              controller: _controller.passwordController,
              hintText: '••••••••',
              prefixIcon: Icons.lock_outline,
              obscureText: obscure,
              suffixIcon: obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              onSuffixTap: _controller.togglePasswordVisibility,
            );
          },
        ),

        // ── Forgot password ──────────────────────────────────────────
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _controller.goToForgotPassword(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text('Lupa Password?', style: AppTypography.link),
          ),
        ),
        const SizedBox(height: 20),

        // ── Masuk button ─────────────────────────────────────────────
        _GradientButton(
          label: 'Masuk',
          onTap: () => _controller.login(context),
        ),
        const SizedBox(height: 24),

        // ── Register link ────────────────────────────────────────────
        Center(
          child: RichText(
            text: TextSpan(
              style: AppTypography.bodySmall,
              children: [
                const TextSpan(text: 'Belum punya akun? '),
                WidgetSpan(
                  child: GestureDetector(
                    onTap: () => _controller.goToRegister(context),
                    child: Text(
                      'Daftar Sekarang',
                      style: AppTypography.linkMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable: Input Field
// ─────────────────────────────────────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;

  const _InputField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.onSuffixTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.inputBorder, width: 1.5),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: AppTypography.inputText,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTypography.inputHint,
          prefixIcon: Icon(prefixIcon, color: AppColors.inputIcon, size: 20),
          suffixIcon: suffixIcon != null
              ? GestureDetector(
                  onTap: onSuffixTap,
                  child: Icon(suffixIcon, color: AppColors.inputIcon, size: 20),
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable: Gradient Button
// ─────────────────────────────────────────────────────────────────────────────
class _GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GradientButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: AppColors.buttonGradient1,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(label, style: AppTypography.buttonText),
        ),
      ),
    );
  }
}
