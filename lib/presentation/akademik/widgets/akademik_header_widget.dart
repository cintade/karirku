// ============================================================
// AKADEMIK HEADER WIDGET
// ============================================================
// Perubahan dari versi sebelumnya:
// - DIHAPUS: ipkSementara — sesuai permintaan, tidak pakai IPK
// - DIGANTI: tampilkan jumlah MK yang sudah diisi nilainya
//   vs total MK yang dipilih (misal "3 / 5 MK dinilai")
// - Stat kedua sekarang: totalSKS (tetap ada)
// ============================================================

import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';

class AkademikHeaderWidget extends StatelessWidget {
  final int totalSKS;
  final int jumlahMK; // total MK yang sudah ditambahkan
  final int jumlahMKDinilai; // MK yang sudah diisi nilainya

  const AkademikHeaderWidget({
    super.key,
    required this.totalSKS,
    required this.jumlahMK,
    required this.jumlahMKDinilai,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C73F0), Color(0xFF6C63FF)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        children: [
          // Avatar icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              shape: BoxShape.circle,
              border:
                  Border.all(color: Colors.white.withOpacity(0.5), width: 2),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'Mata Kuliah Diambil',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Masukkan MK yang sudah kamu ambil beserta nilainya',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.85),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 18),

          // Stats row: Total SKS | MK dinilai
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _statChip(
                icon: Icons.library_books_rounded,
                label: 'Total SKS',
                value: '$totalSKS',
              ),
              const SizedBox(width: 16),
              _statChip(
                icon: Icons.check_circle_outline_rounded,
                label: 'MK Dinilai',
                // Tampilkan "3 / 5" jika ada MK yang belum dinilai
                value: jumlahMK == 0 ? '0' : '$jumlahMKDinilai / $jumlahMK',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
