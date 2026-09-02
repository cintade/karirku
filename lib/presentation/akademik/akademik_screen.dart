// ============================================================
// AKADEMIK SCREEN
// ============================================================
// Perubahan dari versi sebelumnya:
// 1. AkademikHeaderWidget: parameter diganti
//    Dulu: (totalSKS, ipkSementara)
//    Sekarang: (totalSKS, jumlahMK, jumlahMKDinilai)
//
// 2. MataKuliahRowWidget: onNilaiChanged sekarang kirim NilaiHuruf
//    Dulu: onNilaiChanged: (nilaiHuruf, nilaiBobot) → dispatch UpdateNilaiEvent
//    Sekarang: onNilaiChanged: (nilai) → dispatch UpdateNilaiEvent(nilai: nilai)
//
// 3. Dialog konfirmasi submit: tidak tampilkan IPK lagi,
//    tampilkan jumlah MK dan total SKS saja
//
// 4. Dialog sukses: tidak tampilkan IPK,
//    tampilkan jumlah MK yang tersimpan
//
// 5. canSubmit: tidak berubah — masih cek semuaSudahDiNilai
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/app/theme/app_colors.dart';
import '../../../core/di/injection.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_bloc.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_event.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_state.dart';
import 'widgets/akademik_header_widget.dart';
import 'widgets/mata_kuliah_row_widget.dart';
import 'widgets/tambah_mata_kuliah_widget.dart';
import 'widgets/sertifikasi_section_widget.dart'; // BARU

class AkademikScreen extends StatelessWidget {
  final String mahasiswaId;

  const AkademikScreen({super.key, required this.mahasiswaId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AkademikBloc>()
        ..add(LoadAkademikEvent(mahasiswaId: mahasiswaId)),
      child: _AkademikView(mahasiswaId: mahasiswaId),
    );
  }
}

class _AkademikView extends StatelessWidget {
  final String mahasiswaId;
  const _AkademikView({required this.mahasiswaId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: BlocConsumer<AkademikBloc, AkademikState>(
        listener: (context, state) {
          // Sukses submit
          if (state is AkademikSubmitSuccess) {
            _showSuksesDialog(context, state);
          }
          // Error validasi → tampilkan snackbar
          if (state is AkademikLoaded && state.errorValidasi != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.errorValidasi!,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );
          }
        },
        builder: (context, state) {
          if (state is AkademikLoading) return const _LoadingView();
          if (state is AkademikError) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context
                  .read<AkademikBloc>()
                  .add(RetryAkademikEvent(mahasiswaId: mahasiswaId)),
            );
          }
          if (state is AkademikLoaded) {
            return _LoadedView(mahasiswaId: mahasiswaId, state: state);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showSuksesDialog(BuildContext context, AkademikSubmitSuccess state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF10B981), size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              'Data Akademik Tersimpan!',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${state.jumlahMK} mata kuliah dengan total ${state.totalSKS} SKS berhasil disimpan.'
              '${state.jumlahSertifikasiLulus > 0 ? ' Termasuk ${state.jumlahSertifikasiLulus} sertifikat uji kompetensi.' : ''}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Data ini akan digunakan untuk menghitung kesiapan akademikmu terhadap karir yang direkomendasikan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textHint,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // tutup dialog
                  Navigator.pop(
                      context); // kembali ke sebelumnya (AkademikGate)
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Lanjut',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// MAIN LOADED VIEW
// ─────────────────────────────────────────────
class _LoadedView extends StatelessWidget {
  final String mahasiswaId;
  final AkademikLoaded state;

  const _LoadedView({required this.mahasiswaId, required this.state});

  @override
  Widget build(BuildContext context) {
    final canSubmit = state.semuaSudahDiNilai && !state.isSubmitting;

    return Column(
      children: [
        // Header: AppBar custom + stats
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              // AppBar minimal
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded,
                          color: AppColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Data Akademik',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Header stats (totalSKS + jumlah MK dinilai)
              AkademikHeaderWidget(
                totalSKS: state.totalSKS,
                jumlahMK: state.mataKuliahDiambil.length,
                jumlahMKDinilai: state.jumlahMKDenganNilai,
              ),
            ],
          ),
        ),

        // Body: daftar MK + form tambah
        Expanded(
          child: state.mataKuliahDiambil.isEmpty
              ? _EmptyView()
              : ListView(
                  children: [
                    const SizedBox(height: 8),
                    // Form tambah MK
                    const TambahMataKuliahWidget(),
                    // Label daftar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                      child: Text(
                        'Mata Kuliah yang Ditambahkan (${state.mataKuliahDiambil.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    // List MK
                    ...state.mataKuliahDiambil.map((mk) {
                      return MataKuliahRowWidget(
                        mataKuliah: mk,
                        onDelete: () => context.read<AkademikBloc>().add(
                              HapusMataKuliahEvent(
                                  mataKuliahId: mk.mataKuliahId),
                            ),
                        // Sekarang dispatch UpdateNilaiEvent dengan enum
                        onNilaiChanged: (nilaiEnum) =>
                            context.read<AkademikBloc>().add(
                                  UpdateNilaiEvent(
                                    mataKuliahId: mk.mataKuliahId,
                                    nilai: nilaiEnum,
                                  ),
                                ),
                      );
                    }),
                    // BARU: section sertifikasi uji kompetensi (opsional)
                    const SertifikasiSectionWidget(),
                    const SizedBox(height: 16),
                  ],
                ),
        ),

        // Bottom bar: tombol reset + submit
        _BottomBar(
          state: state,
          canSubmit: canSubmit,
          mahasiswaId: mahasiswaId,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// EMPTY STATE (belum ada MK)
// ─────────────────────────────────────────────
class _EmptyView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        const TambahMataKuliahWidget(),
        const SertifikasiSectionWidget(), // BARU
        const Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.library_add_outlined,
                    size: 56, color: AppColors.textHint),
                SizedBox(height: 16),
                Text(
                  'Belum ada mata kuliah',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 8),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Ketik nama mata kuliah di kolom pencarian di atas untuk menambahkannya.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textHint,
                      height: 1.5,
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

// ─────────────────────────────────────────────
// BOTTOM BAR: tombol reset + submit
// ─────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  final AkademikLoaded state;
  final bool canSubmit;
  final String mahasiswaId;

  const _BottomBar({
    required this.state,
    required this.canSubmit,
    required this.mahasiswaId,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppColors.divider),
          ),
        ),
        child: Row(
          children: [
            // Tombol reset (hanya tampil jika ada MK)
            if (state.mataKuliahDiambil.isNotEmpty)
              OutlinedButton(
                onPressed: () => _showKonfirmasiSubmit(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Pratinjau'),
              ),

            if (state.mataKuliahDiambil.isNotEmpty) const SizedBox(width: 12),

            // Tombol Selesai & Simpan
            Expanded(
              child: ElevatedButton.icon(
                onPressed:
                    canSubmit ? () => _showKonfirmasiSubmit(context) : null,
                icon: state.isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle_outline_rounded, size: 18),
                label: Text(
                  state.isSubmitting ? 'Menyimpan...' : 'Selesai & Simpan',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primaryLight,
                  disabledForegroundColor: AppColors.primary.withOpacity(0.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showKonfirmasiSubmit(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Simpan',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan data akademik:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            _summaryRow(
                'Jumlah MK', '${state.mataKuliahDiambil.length} mata kuliah'),
            _summaryRow('Total SKS', '${state.totalSKS} SKS'),
            _summaryRow('MK Dinilai',
                '${state.jumlahMKDenganNilai} / ${state.mataKuliahDiambil.length}'),
            const SizedBox(height: 8),
            const Text(
              'Kamu masih bisa mengedit data ini setelah disimpan.',
              style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textHint,
                  fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cek Lagi',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              context.read<AkademikBloc>().add(
                    SubmitDataAkademikEvent(mahasiswaId: mahasiswaId),
                  );
            },
            child: const Text('Ya, Simpan',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// LOADING VIEW
// ─────────────────────────────────────────────
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 16),
          Text(
            'Memuat data akademik...',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ERROR VIEW
// ─────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat data',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
