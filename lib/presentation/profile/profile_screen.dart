import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';
import 'profile_controller.dart';
import 'widgets/profile_avatar.dart';
import 'widgets/test_summary_chips.dart';
import 'widgets/stat_row.dart';
import 'widgets/profile_menu_tile.dart';
import 'sub_screens/edit_profile_screen.dart';
import 'sub_screens/test_history_screen.dart';
import 'sub_screens/academic_data_screen.dart';
import 'sub_screens/notification_settings_screen.dart';
import 'sub_screens/privacy_security_screen.dart';

/// Halaman Profil: header gradient + avatar inisial, statistik (Match
/// Score / Kesiapan Akademik / Roadmap), tipe dominan (RIASEC/Bakat/DISC),
/// dan menu Akun + Pengaturan. Bottom navigation diasumsikan sudah
/// disediakan oleh shell navigasi utama (di luar file ini).
///
/// CATATAN: fitur upload foto profil DITUNDA dulu (butuh keputusan soal
/// Firebase Storage vs base64-Firestore). Avatar masih pakai inisial
/// seperti semula. Yang sudah aktif di file ini cuma sinkronisasi hasil
/// tes & rekomendasi lewat ProfileController -> TestResultRepository.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController _controller = ProfileController();
  late Future<ProfileData> _future;

  @override
  void initState() {
    super.initState();
    _future = _controller.loadProfile();
  }

  Future<void> _refresh() async {
    final next = _controller.loadProfile();
    setState(() => _future = next);
    await next;
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Keluar', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _controller.logout();
      if (mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<ProfileData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return _buildError(
                snapshot.error?.toString() ?? 'Terjadi kesalahan.');
          }

          final data = snapshot.data!;
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(data),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.padding,
                      16,
                      AppDimens.padding,
                      AppDimens.padding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatRow(
                          matchScore: data.testResult.matchScore,
                          kesiapanAkademik: data.testResult.kesiapanAkademik,
                          roadmapCompleted: data.testResult.roadmapCompleted,
                          roadmapTotal: data.testResult.roadmapTotal,
                        ),
                        const SizedBox(height: 14),
                        _buildDominantTypeCard(data),
                        const SizedBox(height: 22),
                        _buildSectionLabel('AKUN'),
                        const SizedBox(height: 10),
                        _buildMenuCard([
                          ProfileMenuTile(
                            icon: Icons.person_outline,
                            iconColor: AppColors.purple,
                            title: 'Edit Profil',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    EditProfileScreen(user: data.user),
                              ),
                            ).then((_) => _refresh()),
                          ),
                          ProfileMenuTile(
                            icon: Icons.bar_chart_rounded,
                            iconColor: AppColors.secondary,
                            title: 'Riwayat Tes',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const TestHistoryScreen()),
                            ),
                          ),
                          ProfileMenuTile(
                            icon: Icons.school_outlined,
                            iconColor: AppColors.orange,
                            title: 'Data Akademik',
                            showDivider: false,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AcademicDataScreen(user: data.user),
                              ),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 22),
                        _buildSectionLabel('PENGATURAN'),
                        const SizedBox(height: 10),
                        _buildMenuCard([
                          ProfileMenuTile(
                            icon: Icons.notifications_outlined,
                            iconColor: AppColors.orange,
                            title: 'Notifikasi',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const NotificationSettingsScreen(),
                              ),
                            ),
                          ),
                          ProfileMenuTile(
                            icon: Icons.lock_outline,
                            iconColor: AppColors.textMedium,
                            title: 'Privasi & Keamanan',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PrivacySecurityScreen(),
                              ),
                            ),
                          ),
                          ProfileMenuTile(
                            icon: Icons.logout_rounded,
                            iconColor: AppColors.error,
                            title: 'Keluar',
                            isDestructive: true,
                            showDivider: false,
                            onTap: _handleLogout,
                          ),
                        ]),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(ProfileData data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
          AppDimens.padding, 56, AppDimens.padding, 28),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          ProfileAvatar(initials: data.initials),
          const SizedBox(height: 14),
          Text(
            data.fullName.isEmpty ? '-' : data.fullName,
            style: AppTypography.heading1,
          ),
          const SizedBox(height: 4),
          Text(
            data.nimAndProgram,
            style: AppTypography.subtitle1
                .copyWith(color: Colors.white.withOpacity(0.85)),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              if (data.user.university.isNotEmpty) _pill(data.user.university),
              if (data.user.semester.isNotEmpty)
                _pill('Semester ${data.user.semester}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Text(text, style: AppTypography.labelWhite),
    );
  }

  Widget _buildDominantTypeCard(ProfileData data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TIPE DOMINAN',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textMedium,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 10),
          TestSummaryChips(
            riasecCode: data.testResult.riasecCode,
            bakatDominan: data.testResult.bakatDominan,
            discCode: data.testResult.discCode,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.textMedium,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center, style: AppTypography.body),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  setState(() => _future = _controller.loadProfile()),
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
