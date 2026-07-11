import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'register_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final RegisterController _controller;
  int _step = 1;

  @override
  void initState() {
    super.initState();
    _controller = RegisterController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Pindah dari step 1 ke step 2 dengan validasi dulu
  void _nextStep() {
    final error = _controller.validateStep1();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }
    setState(() => _step = 2);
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

          // ── Scrollable white card ───────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 220),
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
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                      child: _step == 1
                          ? _buildStep1(context)
                          : _buildStep2(context),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Loading overlay ─────────────────────────────────────
          ValueListenableBuilder<bool>(
            valueListenable: _controller.isLoading,
            builder: (_, loading, __) {
              if (!loading) return const SizedBox.shrink();
              return Container(
                color: Colors.black.withOpacity(0.4),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Header gradient teal
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF43C6AC), Color(0xFF3A7BD5)],
        ),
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
                'REGISTRASI DATA PRIBADI',
                style: AppTypography.labelWhite.copyWith(
                  letterSpacing: 2,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withOpacity(0.4), width: 2),
                ),
                child: const Center(
                  child: Text('✨', style: TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(height: 14),
              Text('Buat Akun Baru', style: AppTypography.heading2),
              const SizedBox(height: 6),
              Text(
                'Bergabung & mulai rencanakan kariemu',
                style: AppTypography.subtitle,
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
  // Step 1 — Data Pribadi
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildStep1(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepLabel(label: 'Langkah 1 dari 2 — Data Pribadi'),
        const SizedBox(height: 16),

        // Nama Depan & Belakang
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NAMA DEPAN', style: AppTypography.label),
                  const SizedBox(height: 8),
                  _InputField(
                    controller: _controller.firstNameController,
                    hintText: 'Masukan nama\ndepan anda',
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NAMA BELAKANG', style: AppTypography.label),
                  const SizedBox(height: 8),
                  _InputField(
                    controller: _controller.lastNameController,
                    hintText: 'Masukan nama\nbelakang anda',
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Text('EMAIL', style: AppTypography.label),
        const SizedBox(height: 8),
        _InputField(
          controller: _controller.emailController,
          hintText: 'Masukan alamat email kamu yang valid',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),

        Text('NOMOR HP', style: AppTypography.label),
        const SizedBox(height: 8),
        _InputField(
          controller: _controller.phoneController,
          hintText: '08XXXXXXXXXX',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),

        Text('PASSWORD', style: AppTypography.label),
        const SizedBox(height: 8),
        ValueListenableBuilder<bool>(
          valueListenable: _controller.obscurePassword,
          builder: (_, obscure, __) => _InputField(
            controller: _controller.passwordController,
            hintText: 'Min. 8 karakter + angka',
            prefixIcon: Icons.lock_outline,
            obscureText: obscure,
            suffixIcon: obscure
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            onSuffixTap: _controller.togglePassword,
          ),
        ),
        const SizedBox(height: 16),

        Text('KONFIRMASI PASSWORD', style: AppTypography.label),
        const SizedBox(height: 8),
        ValueListenableBuilder<bool>(
          valueListenable: _controller.obscureConfirm,
          builder: (_, obscure, __) => _InputField(
            controller: _controller.confirmPasswordController,
            hintText: 'Min. 8 karakter + angka',
            prefixIcon: Icons.lock_outline,
            obscureText: obscure,
            suffixIcon: obscure
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            onSuffixTap: _controller.toggleConfirm,
          ),
        ),
        const SizedBox(height: 24),

        _GradientButton(label: 'Lanjutkan →', onTap: _nextStep),
        const SizedBox(height: 16),

        Center(
          child: RichText(
            text: TextSpan(
              style: AppTypography.bodySmall,
              children: [
                const TextSpan(text: 'Sudah punya akun? '),
                WidgetSpan(
                  child: GestureDetector(
                    onTap: () => _controller.goToLogin(context),
                    child: Text('Masuk', style: AppTypography.linkMedium),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Step 2 — Data Akademik
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildStep2(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepLabel(label: 'Langkah 2 dari 2 — Data Akademik'),
        const SizedBox(height: 16),
        Text('UNIVERSITAS', style: AppTypography.label),
        const SizedBox(height: 8),
        _InputField(
          controller: _controller.universityController,
          hintText: 'Universitas Pancasila',
        ),
        const SizedBox(height: 16),
        Text('PROGRAM STUDI', style: AppTypography.label),
        const SizedBox(height: 8),
        _InputField(
          controller: _controller.studyProgramController,
          hintText: 'Teknik Informatika',
        ),
        const SizedBox(height: 16),
        Text('JENJANG AKADEMIK', style: AppTypography.label),
        const SizedBox(height: 8),
        ValueListenableBuilder<String>(
          valueListenable: _controller.selectedJenjang,
          builder: (_, selected, __) => _JenjangSelector(
            selected: selected,
            options: const ['S1', 'D3'],
            onSelect: _controller.setJenjang,
          ),
        ),
        const SizedBox(height: 16),
        Text('SEMESTER AKTIF', style: AppTypography.label),
        const SizedBox(height: 8),
        _InputField(
          controller: _controller.semesterController,
          hintText: 'Masukan semester kamu saat ini',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        Text('NIM', style: AppTypography.label),
        const SizedBox(height: 8),
        _InputField(
          controller: _controller.nimController,
          hintText: 'Masukan NIM kamu',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _OutlineButton(
                label: '← Kembali',
                onTap: () => setState(() => _step = 1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GradientButton(
                label: 'Lanjutkan →',
                // Panggil register ke Firebase
                onTap: () => _controller.register(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step Label chip
// ─────────────────────────────────────────────────────────────────────────────
class _StepLabel extends StatelessWidget {
  final String label;
  const _StepLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF0FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Input Field
// ─────────────────────────────────────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final int maxLines;

  const _InputField({
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.onSuffixTap,
    this.maxLines = 1,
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
        maxLines: obscureText ? 1 : maxLines,
        style: AppTypography.inputText,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTypography.inputHint.copyWith(fontSize: 13),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: AppColors.inputIcon, size: 20)
              : null,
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
// Jenjang Selector
// ─────────────────────────────────────────────────────────────────────────────
class _JenjangSelector extends StatelessWidget {
  final String selected;
  final List<String> options;
  final ValueChanged<String> onSelect;

  const _JenjangSelector({
    required this.selected,
    required this.options,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.inputBorder, width: 1.5),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 40,
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.buttonGradient1 : null,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    opt,
                    style: isSelected
                        ? AppTypography.buttonText.copyWith(fontSize: 14)
                        : AppTypography.body.copyWith(
                            color: AppColors.textMedium,
                            fontSize: 14,
                          ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Gradient Button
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
        child: Center(child: Text(label, style: AppTypography.buttonText)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Outline Button
// ─────────────────────────────────────────────────────────────────────────────
class _OutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _OutlineButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.inputBorder, width: 1.5),
        ),
        child: Center(
          child: Text(label, style: AppTypography.buttonTextDark),
        ),
      ),
    );
  }
}
