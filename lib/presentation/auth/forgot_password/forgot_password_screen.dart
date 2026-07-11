import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int _currentStep = 0; // 0 = isi email, 1 = link terkirim

  final TextEditingController _emailController = TextEditingController();

  bool _isSending = false;
  String? _errorMessage;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _emailController.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  // ── Kirim email reset password lewat Firebase Auth bawaan ────────────────
  // Tidak perlu backend/Cloud Function sama sekali — Firebase yang generate
  // link aman + halaman "buat password baru"-nya sendiri.
  Future<void> _kirimLinkReset() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMessage = 'Masukkan email yang valid dulu ya.');
      return;
    }

    setState(() {
      _isSending = true;
      _errorMessage = null;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _currentStep = 1;
      });
      _mulaiCooldown();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _errorMessage = _pesanError(e.code);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _errorMessage = 'Terjadi kesalahan. Cek koneksi internet, coba lagi.';
      });
    }
  }

  String _pesanError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
        return 'Email tidak terdaftar.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa menit lagi.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah, coba lagi.';
      default:
        return 'Gagal mengirim email, coba lagi.';
    }
  }

  void _mulaiCooldown() {
    setState(() => _cooldownSeconds = 60);
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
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

          // ── Scrollable content with white card ─────────────────
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Spacer agar card overlap ke header
                  const SizedBox(height: 250),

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
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                      child: _buildContent(context),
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
              // label + back button row
              Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    'LUPA PASSWORD',
                    style: AppTypography.labelWhite.copyWith(
                      letterSpacing: 2,
                      fontSize: 11,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // icon circle
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 2,
                  ),
                ),
                child: const Center(
                  child: Text('🔐', style: TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(height: 14),

              Text('Lupa Password?', style: AppTypography.heading2),
              const SizedBox(height: 6),
              Text(
                'Jangan khawatir, kami akan membantu\nkamu untuk reset passwordmu',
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
  // Content (di dalam white card)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Step indicator ──────────────────────────────────────────
        _buildStepIndicator(),
        const SizedBox(height: 20),

        if (_currentStep == 0)
          ..._buildStepEmail()
        else
          ..._buildStepTerkirim(),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Step 1: isi email
  // ─────────────────────────────────────────────────────────────────────────
  List<Widget> _buildStepEmail() {
    return [
      _buildInfoCard(
        emoji: '📩',
        text: 'Masukkan email yang terdaftar. Kami akan kirimkan link '
            'untuk membuat password baru.',
      ),
      const SizedBox(height: 20),
      Text('EMAIL TERDAFTAR', style: AppTypography.label),
      const SizedBox(height: 8),
      _buildEmailField(),
      if (_errorMessage != null) ...[
        const SizedBox(height: 8),
        Text(
          _errorMessage!,
          style: AppTypography.bodySmall.copyWith(color: Colors.red),
        ),
      ],
      const SizedBox(height: 22),
      _buildPrimaryButton(
        label: 'Kirim Link Reset Password',
        isLoading: _isSending,
        onTap: _isSending ? null : _kirimLinkReset,
      ),
      const SizedBox(height: 16),
      Center(
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Text('← Kembali ke Login', style: AppTypography.link),
        ),
      ),
      const SizedBox(height: 4),
    ];
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Step 2: link sudah terkirim
  // ─────────────────────────────────────────────────────────────────────────
  List<Widget> _buildStepTerkirim() {
    return [
      Center(
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.mark_email_read_rounded,
                    color: Colors.green, size: 32),
              ),
            ),
            const SizedBox(height: 16),
            Text('Link Terkirim!', style: AppTypography.heading2),
            const SizedBox(height: 8),
            Text(
              'Kami sudah mengirim link reset password ke:',
              style: AppTypography.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              _emailController.text.trim(),
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Buka email kamu (cek juga folder spam), lalu klik link '
              'di dalamnya untuk membuat password baru.',
              style: AppTypography.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      if (_errorMessage != null) ...[
        Text(
          _errorMessage!,
          style: AppTypography.bodySmall.copyWith(color: Colors.red),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
      ],
      _buildPrimaryButton(
        label: _cooldownSeconds > 0
            ? 'Kirim Ulang (${_cooldownSeconds}s)'
            : 'Kirim Ulang Link',
        isLoading: _isSending,
        onTap: (_isSending || _cooldownSeconds > 0) ? null : _kirimLinkReset,
      ),
      const SizedBox(height: 16),
      Center(
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Text('← Kembali ke Login', style: AppTypography.link),
        ),
      ),
      const SizedBox(height: 4),
    ];
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Step Indicator
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildStepIndicator() {
    const steps = ['AKUN', 'VERIFIKASI'];
    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          final stepIndex = i ~/ 2;
          final isCompleted = stepIndex < _currentStep;
          return Expanded(
            child: Container(
              height: 2,
              color: isCompleted ? AppColors.primary : AppColors.stepConnector,
            ),
          );
        }
        final stepIndex = i ~/ 2;
        final isActive = stepIndex == _currentStep;
        final isCompleted = stepIndex < _currentStep;
        return Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive || isCompleted
                    ? AppColors.primary
                    : AppColors.stepInactive,
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 14)
                    : Text(
                        '${stepIndex + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              steps[stepIndex],
              style: isActive
                  ? AppTypography.stepLabelActive
                  : AppTypography.stepLabel,
            ),
          ],
        );
      }),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Info Card
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildInfoCard({required String emoji, required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textDark,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Email Field
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildEmailField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.inputBorder, width: 1.5),
      ),
      child: TextField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        style: AppTypography.inputText,
        decoration: InputDecoration(
          hintText: 'budi@gmail.com',
          hintStyle: AppTypography.inputHint,
          prefixIcon: const Icon(
            Icons.email_outlined,
            color: AppColors.inputIcon,
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Tombol primer generic (dipakai untuk kirim & kirim ulang)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPrimaryButton({
    required String label,
    required bool isLoading,
    required VoidCallback? onTap,
  }) {
    final disabled = onTap == null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: AppColors.buttonGradient1,
          borderRadius: BorderRadius.circular(14),
          boxShadow: disabled
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Opacity(
          opacity: disabled ? 0.6 : 1,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              else ...[
                Text(label, style: AppTypography.buttonText),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
