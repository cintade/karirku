import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import '../test_list_screen.dart';

/// Kartu tes individual
/// Menampilkan: nama tes, tipe, jumlah soal, estimasi waktu, status selesai/belum
class TestCard extends StatelessWidget {
  final TestModel test;
  final VoidCallback onTap;

  const TestCard({
    super.key,
    required this.test,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          // Border tipis berwarna accent saat selesai
          border: test.isDone
              ? Border.all(
                  color: test.accentColor.withOpacity(0.3),
                  width: 1.5,
                )
              : Border.all(color: AppColors.inputBorder, width: 1),
        ),
        child: Row(
          children: [
            // ── Icon emoji dalam lingkaran warna accent ─────────
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: test.accentColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  test.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // ── Info tes ─────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama tes + subtitle (bold + normal)
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: test.title,
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.textDark,
                          ),
                        ),
                        TextSpan(
                          text: ' ${test.subtitle}',
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.w400,
                            fontSize: 15,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Tipe · jumlah soal · estimasi waktu
                  Text(
                    '${test.type} · ${test.totalQuestions} soal · ~${test.estimatedMinutes} menit',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // ── Badge status Selesai / Lanjutkan ─────────────────
            _StatusBadge(isDone: test.isDone, accentColor: test.accentColor),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Badge status: "✓ Selesai" (hijau) / "Lanjutkan" (ungu/gradient)
// ─────────────────────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final bool isDone;
  final Color accentColor;

  const _StatusBadge({required this.isDone, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    if (isDone) {
      // Badge hijau "✓ Selesai"
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_rounded,
              size: 12,
              color: Color(0xFF2E7D32),
            ),
            const SizedBox(width: 3),
            Text(
              'Selesai',
              style: AppTypography.stepLabel.copyWith(
                color: const Color(0xFF2E7D32),
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    // Badge "Lanjutkan" dengan warna accent tes
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Lanjutkan',
        style: AppTypography.stepLabel.copyWith(
          color: accentColor,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}
