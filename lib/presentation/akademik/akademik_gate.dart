import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/core/di/injection.dart';
import 'package:karirku/data/repositories/akademik/akademik_repository.dart';
import 'package:karirku/presentation/akademik/akademik_screen.dart';

/// Wrapper yang mengecek data akademik sebelum lanjut ke halaman tes
class AkademikGate extends StatelessWidget {
  /// Halaman tujuan setelah data akademik terisi
  final Widget destination;

  const AkademikGate({super.key, required this.destination});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return FutureBuilder<bool>(
      future: getIt<AkademikRepository>().sudahIsiDataAkademik(uid),
      builder: (context, snapshot) {
        // Loading
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        final sudahIsi = snapshot.data!;

        // Sudah isi → langsung ke tujuan
        if (sudahIsi) return destination;

        // Belum isi → tampilkan notif + tombol ke akademik
        return _BelumIsiAkademikScreen(uid: uid, destination: destination);
      },
    );
  }
}

class _BelumIsiAkademikScreen extends StatelessWidget {
  final String uid;
  final Widget destination;

  const _BelumIsiAkademikScreen({
    required this.uid,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ilustrasi
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 52,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Data Akademik Belum Diisi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Sebelum memulai tes, kamu perlu mengisi data mata kuliah dan nilai terlebih dahulu. Data ini digunakan untuk menghitung rekomendasi karir yang tepat.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 32),

            // Tombol ke halaman akademik
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AkademikScreen(mahasiswaId: uid),
                    ),
                  );
                  // Setelah kembali dari akademik, cek lagi
                  if (context.mounted) {
                    final sudah = await getIt<AkademikRepository>()
                        .sudahIsiDataAkademik(uid);
                    if (sudah && context.mounted) {
                      // Data sudah diisi → lanjut ke tes
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => destination),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text(
                  'Isi Data Akademik Sekarang',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Kembali',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
