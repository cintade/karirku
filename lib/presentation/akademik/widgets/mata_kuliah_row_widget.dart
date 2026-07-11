// ============================================================
// MATA KULIAH ROW WIDGET
// ============================================================
// Perubahan dari versi sebelumnya:
// - onNilaiChanged sekarang mengirim NilaiHuruf enum langsung,
//   bukan (String nilaiHuruf, double nilaiBobot)
// - Alasannya: nilaiTengah dan nilaiNormalisasi sudah otomatis
//   dari enum, UI tidak perlu tahu tentang konversi nilai
// - Tampilkan nilai tengah sebagai subtitle di chip nilai
//   (misal "A → 90") agar user tau konversinya transparan
// ============================================================

import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/data/models/akademik/mata_kuliah_model.dart';

class MataKuliahRowWidget extends StatelessWidget {
  final MataKuliahDiambilModel mataKuliah;
  final VoidCallback onDelete;
  // Sekarang kirim NilaiHuruf enum, bukan (String, double)
  final Function(NilaiHuruf nilai) onNilaiChanged;

  const MataKuliahRowWidget({
    super.key,
    required this.mataKuliah,
    required this.onDelete,
    required this.onNilaiChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Nama MK + kode
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mataKuliah.namaMataKuliah,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  mataKuliah.kodeMataKuliah,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),

          // SKS badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${mataKuliah.sks} sks',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Tombol pilih nilai
          _NilaiChip(
            nilaiHuruf: mataKuliah.nilaiHuruf,
            onChanged: onNilaiChanged, // kirim enum langsung
          ),

          const SizedBox(width: 6),

          // Tombol hapus
          GestureDetector(
            onTap: () => _showDeleteConfirm(context),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.08),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: AppColors.error.withOpacity(0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Mata Kuliah?',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        content: Text(
          'Hapus "${mataKuliah.namaMataKuliah}" dari daftar?',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              onDelete();
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Chip untuk tampilkan nilai yang dipilih
// Tap → buka bottom sheet pilih nilai
// ─────────────────────────────────────────────
class _NilaiChip extends StatelessWidget {
  final String nilaiHuruf; // '' jika belum dipilih
  final Function(NilaiHuruf) onChanged;

  const _NilaiChip({required this.nilaiHuruf, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // Parse enum dari label saat ini (null jika belum pilih)
    final selected =
        nilaiHuruf.isNotEmpty ? NilaiHuruf.fromLabel(nilaiHuruf) : null;

    return GestureDetector(
      onTap: () => _showNilaiPicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected != null
              ? _warnaNilai(selected).withOpacity(0.1)
              : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected != null
                ? _warnaNilai(selected).withOpacity(0.4)
                : AppColors.primary.withOpacity(0.3),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  selected?.label ?? 'Nilai',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected != null
                        ? _warnaNilai(selected)
                        : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 14,
                  color: selected != null
                      ? _warnaNilai(selected)
                      : AppColors.primary,
                ),
              ],
            ),
            // Tampilkan nilai tengah di bawah huruf — transparan ke user
            if (selected != null)
              Text(
                '${selected.nilaiTengah.toInt()}',
                style: TextStyle(
                  fontSize: 9,
                  color: _warnaNilai(selected).withOpacity(0.7),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showNilaiPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NilaiPickerSheet(
        nilaiSaatIni: nilaiHuruf,
        onSelected: (n) {
          onChanged(n); // kirim enum langsung ke parent
          Navigator.pop(context);
        },
      ),
    );
  }

  // Warna berdasarkan kualitas nilai
  Color _warnaNilai(NilaiHuruf n) {
    if (n.nilaiTengah >= 74) return const Color(0xFF10B981); // hijau: A, A-, B+
    if (n.nilaiTengah >= 66) return const Color(0xFF3B82F6); // biru: B, B-
    if (n.nilaiTengah >= 58) return const Color(0xFFF59E0B); // kuning: C+, C
    return const Color(0xFFEF4444); // merah: D, E
  }
}

// ─────────────────────────────────────────────
// Bottom sheet pilih nilai
// Menampilkan label + nilai tengah + normalisasi
// ─────────────────────────────────────────────
class _NilaiPickerSheet extends StatelessWidget {
  final String nilaiSaatIni;
  final Function(NilaiHuruf) onSelected;

  const _NilaiPickerSheet({
    required this.nilaiSaatIni,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Pilih Nilai',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),

          // Penjelasan nilai tengah agar mahasiswa paham
          const Text(
            'Pilih nilai sesuai transkrip. Angka di bawah huruf adalah nilai tengah range yang digunakan untuk menghitung kesiapan akademik.',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          // Grid semua opsi nilai
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: NilaiHuruf.values.map((n) {
              final isSelected = n.label == nilaiSaatIni;
              return GestureDetector(
                onTap: () => onSelected(n),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 76,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColors.primary : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.divider,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Huruf nilai
                      Text(
                        n.label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color:
                              isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      // Nilai tengah (misal "90")
                      Text(
                        '${n.nilaiTengah.toInt()}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? Colors.white.withOpacity(0.9)
                              : AppColors.textSecondary,
                        ),
                      ),
                      // Normalisasi kecil di bawah (misal "0.90")
                      Text(
                        n.nilaiNormalisasi.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 9,
                          color: isSelected
                              ? Colors.white.withOpacity(0.7)
                              : AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 12),

          // Info kecil tentang fungsi nilai normalisasi
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 14, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Nilai normalisasi (0.00–1.00) digunakan untuk menghitung persentase kesiapan akademikmu terhadap karir yang direkomendasikan.',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.primary.withOpacity(0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
