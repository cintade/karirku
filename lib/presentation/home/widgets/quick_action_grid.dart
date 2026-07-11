import 'package:firebase_auth/firebase_auth.dart'; // ← tambah import ini
import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/presentation/akademik/akademik_screen.dart';
import 'package:karirku/presentation/akademik/akademik_gate.dart';
import 'package:karirku/presentation/test/test_list_screen.dart';
import 'package:karirku/presentation/rekomendasi/hasil_rekomendasi_screen.dart';

/// Grid aksi cepat: Mulai Tes, Rekomendasi, Mapping MK, Roadmap, Data Akademik
class QuickActionGrid extends StatelessWidget {
  final ValueChanged<int> onTabChange;

  const QuickActionGrid({super.key, required this.onTabChange});

  @override
  Widget build(BuildContext context) {
    // ← Ambil UID di sini, bukan di dalam const constructor
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Aksi Cepat', style: AppTypography.heading3),
          const SizedBox(height: 14),

          // ── Baris 1: Tes + Rekomendasi ──────────────────────────
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  emoji: '🧪',
                  title: 'Mulai Tes',
                  subtitle: '3 tes tersedia',
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF6C63FF), Color(0xFF8B83FF)],
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AkademikGate(
                        destination:
                            TestListScreen(), // ← ganti dengan halaman tes kamu
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionCard(
                  emoji: '🎯',
                  title: 'Rekomendasi',
                  subtitle: 'Top 3 karir',
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF43C6AC), Color(0xFF3A9BD5)],
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HasilRekomendasiScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Baris 2: Mapping MK + Roadmap ───────────────────────
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  emoji: '🗺️',
                  title: 'Mapping MK',
                  subtitle: '61 MK terpeta',
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  onTap: () => onTabChange(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionCard(
                  emoji: '🚀',
                  title: 'Roadmap',
                  subtitle: '12 langkah',
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                  ),
                  onTap: () => onTabChange(3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Baris 3: Data Akademik (full width) ─────────────────
          _ActionCardWide(
            emoji: '📚',
            title: 'Data Akademik',
            subtitle: 'Kelola mata kuliah & nilai yang sudah diambil',
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                // ✅ Hapus 'const', pakai uid yang sudah diambil di atas
                builder: (_) => AkademikScreen(mahasiswaId: uid),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Card normal (setengah lebar) ─────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _ActionCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // height: 96, ← HAPUS fixed height
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.30),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // ← tambah ini
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8), // ← ganti spaceBetween dengan SizedBox
            Text(
              title,
              style: AppTypography.buttonText.copyWith(fontSize: 13),
              maxLines: 1, // ← tambah
              overflow: TextOverflow.ellipsis, // ← tambah
            ),
            Text(
              subtitle,
              style: AppTypography.subtitle.copyWith(
                fontSize: 10,
                color: Colors.white.withOpacity(0.8),
              ),
              maxLines: 1, // ← tambah
              overflow: TextOverflow.ellipsis, // ← tambah
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Card lebar penuh (full width) ────────────────────────────────────────────
class _ActionCardWide extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _ActionCardWide({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.30),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Emoji besar
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
            const SizedBox(width: 16),
            // Teks
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.buttonText.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.subtitle.copyWith(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
            // Arrow icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
