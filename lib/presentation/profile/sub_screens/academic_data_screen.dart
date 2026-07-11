import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';
import 'package:karirku/data/repositories/auth_repository.dart';
import 'edit_profile_screen.dart';

/// Tampilan ringkas data akademik user (universitas, prodi, jenjang,
/// semester, NIM) dengan tombol pintas ke EditProfileScreen.
class AcademicDataScreen extends StatelessWidget {
  final UserModel user;

  const AcademicDataScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Data Akademik', style: TextStyle(color: AppColors.textDark)),
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimens.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(AppDimens.radius),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _row('Universitas', user.university),
                  _row('Program Studi', user.studyProgram),
                  _row('Jenjang', user.jenjang),
                  _row('Semester', user.semester),
                  _row('NIM', user.nim, showDivider: false),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: AppDimens.buttonHeight,
              child: OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.pinggir),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radius),
                  ),
                ),
                child: Text('Ubah Data Akademik', style: AppTypography.button2title),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool showDivider = true}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTypography.subtitleDark),
              Flexible(
                child: Text(
                  value.isEmpty ? '-' : value,
                  textAlign: TextAlign.right,
                  style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.divider),
      ],
    );
  }
}
