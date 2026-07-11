import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/presentation/test/sternberg/bloc/sternberg_bloc.dart';
import 'package:karirku/data/models/test/sternberg_model.dart.dart';
import 'package:karirku/data/repositories/test/sternberg_repository.dart';
import 'package:karirku/presentation/test/sternberg/hasil_sternberg_screen.dart';
import 'package:karirku/data/repositories/test/hasil_bakat_repository.dart';

class SternbergScreen extends StatelessWidget {
  /// Dipanggil setelah RIASEC selesai, sebelum DISC
  /// [onSelesai] dipanggil ketika Sternberg selesai → lanjut ke DISC
  final VoidCallback? onSelesai;

  const SternbergScreen({super.key, this.onSelesai});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return BlocProvider(
      create: (_) => SternbergBloc(repository: SternbergRepository())
        ..add(LoadSternbergEvent(mahasiswaId: uid)),
      child: _SternbergView(mahasiswaId: uid, onSelesai: onSelesai),
    );
  }
}

class _SternbergView extends StatelessWidget {
  final String mahasiswaId;
  final VoidCallback? onSelesai;
  const _SternbergView({required this.mahasiswaId, this.onSelesai});

  @override
  Widget build(BuildContext context) {
    // CATATAN PERBAIKAN BUG:
    // Sebelumnya HasilSternbergScreen ditampilkan lewat Navigator.push()
    // di dalam `listener`, sementara `builder` di bawahnya tidak punya
    // case untuk state SternbergSubmitSuccess sehingga jatuh ke default
    // (_LoadingView -> "Memuat soal Sternberg..."). Waktu tombol "Lanjut"
    // ditekan, Navigator.pop() membuka lagi layar loading itu SEBELUM
    // pindah ke DISC, jadi kelihatan seperti "nyangkut" balik ke Sternberg.
    //
    // Perbaikannya: HasilSternbergScreen sekarang jadi bagian dari
    // `builder` biasa (bukan route terpisah), jadi tidak ada lagi
    // push/pop yang bisa balapan dengan pindah tahap ke DISC.
    return BlocConsumer<SternbergBloc, SternbergState>(
      listener: (context, state) {
        if (state is SternbergError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: Colors.red,
          ));
        }
      },
      builder: (context, state) {
        if (state is SternbergLoading) return const _LoadingView();
        if (state is SternbergError) return _ErrorView(message: state.message);
        if (state is SternbergLoaded) {
          return _SoalView(state: state, mahasiswaId: mahasiswaId);
        }
        if (state is SternbergSubmitSuccess) {
          return _HasilView(
            mahasiswaId: mahasiswaId,
            hasil: state.hasil,
            onSelesai: onSelesai,
          );
        }
        return const _LoadingView();
      },
    );
  }
}

// ─── View Hasil (dulu di-push sebagai route terpisah, sekarang inline) ─────
class _HasilView extends StatelessWidget {
  final String mahasiswaId;
  final HasilSternberg hasil;
  final VoidCallback? onSelesai;

  const _HasilView({
    required this.mahasiswaId,
    required this.hasil,
    required this.onSelesai,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: HasilBakatRepository().getHasil(mahasiswaId),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(
            backgroundColor: Color(0xFFF8F7FF),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final hasilBakat = snap.data!;
        return HasilSternbergScreen(
          skorPerkategori: hasilBakat?.skorPerkategori ??
              {
                'analitis': hasil.skorAnalitis,
                'kreatif': hasil.skorKreatif,
                'praktis': hasil.skorPraktis,
              },
          kategoriHasil: hasilBakat?.kategoriHasil ?? '',
          deskripsiDominan: hasilBakat?.deskripsi ?? '',
          skorPersubtes: hasilBakat?.skorPersubtes,
          // Tidak perlu Navigator.pop() lagi karena HasilSternbergScreen
          // ini bukan route yang di-push, jadi langsung panggil onSelesai
          // untuk memberi tahu TesFlowScreen supaya pindah ke tahap DISC.
          onLanjut: () => onSelesai?.call(),
        );
      },
    );
  }
}

// ─── View Soal ────────────────────────────────────────────────────────────────
class _SoalView extends StatelessWidget {
  final SternbergLoaded state;
  final String mahasiswaId;
  const _SoalView({required this.state, required this.mahasiswaId});

  static const _kategoriColor = {
    'analitis': Color(0xFF1565C0),
    'kreatif': Color(0xFF6A1B9A),
    'praktis': Color(0xFF2E7D32),
  };
  static const _kategoriEmoji = {
    'analitis': '🧠',
    'kreatif': '💡',
    'praktis': '⚙️',
  };

  @override
  Widget build(BuildContext context) {
    final soal = state.currentSoal;
    final bloc = context.read<SternbergBloc>();
    final color = _kategoriColor[soal.dimensi] ?? const Color(0xFF1A1A2E);
    final emoji = _kategoriEmoji[soal.dimensi] ?? '📝';
    final pilihan = state.jawabanSaat;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            _buildHeader(context, color, emoji, soal),

            // ── Progress bar ──
            _buildProgress(color),

            // ── Soal + Pilihan ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Pertanyaan
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Badge dimensi + format
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              soal.format.isNotEmpty
                                  ? soal.format
                                  : soal.dimensi,
                              style: TextStyle(
                                fontSize: 11,
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          // Konteks/instruksi soal (jika ada)
                          if (soal.konteks.isNotEmpty) ...[
                            Text(
                              soal.konteks,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF757575),
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          // Pernyataan/pertanyaan utama
                          Text(
                            soal.pernyataan,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A2E),
                              height: 1.5,
                            ),
                          ),

                          // Gambar soal (untuk format figural)
                          if (soal.gambarSoalUrl != null) ...[
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                soal.gambarSoalUrl!,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return Container(
                                    height: 180,
                                    alignment: Alignment.center,
                                    child: const CircularProgressIndicator(
                                        strokeWidth: 2),
                                  );
                                },
                                errorBuilder: (context, error, stack) {
                                  return Container(
                                    height: 120,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.broken_image_rounded,
                                            color: Color(0xFFBDBDBD), size: 32),
                                        SizedBox(height: 8),
                                        Text(
                                          'Gambar tidak dapat dimuat',
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF9E9E9E)),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Pilihan A B C D
                    ...soal.pilihan.map((p) {
                      final isSelected = pilihan == p.huruf;
                      return _PilihanTile(
                        huruf: p.huruf,
                        teks: p.teks,
                        isSelected: isSelected,
                        color: color,
                        onTap: () => bloc.add(JawabSternbergEvent(
                          docId: soal.docId,
                          pilihan: p.huruf,
                        )),
                      );
                    }),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),

            // ── Bottom navigation ──
            _buildBottomBar(context, bloc, color),
          ],
        ),
      ),
    );
  }

  // ── Header ala "Tes Bakat Sternberg" (lihat referensi desain) ──
  // Header sekarang polos/putih dengan tombol back bulat abu-abu,
  // judul statis "Tes Bakat Sternberg", dan badge "x / total" di kanan.
  // Warna kategori (color) tidak lagi dipakai untuk background header,
  // hanya dipakai untuk badge & progress bar di bawahnya.
  Widget _buildHeader(BuildContext context, Color color, String emoji,
      SoalSternbergModel soal) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: Colors.white,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F1F5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Color(0xFF1A1A2E), size: 14),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Tes Bakat Sternberg',
              style: TextStyle(
                color: Color(0xFF1A1A2E),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${state.currentIndex + 1}/${state.totalSoal}',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Progress bar tipis di bawah header, mengikuti warna kategori soal.
  Widget _buildProgress(Color color) {
    return Container(
      height: 4,
      color: const Color(0xFFEEEEEE),
      child: FractionallySizedBox(
        widthFactor: (state.currentIndex + 1) / state.totalSoal,
        alignment: Alignment.centerLeft,
        child: Container(color: color),
      ),
    );
  }

  Widget _buildBottomBar(
      BuildContext context, SternbergBloc bloc, Color color) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Tombol kembali
          if (!state.isFirst)
            OutlinedButton.icon(
              onPressed: () => bloc.add(PrevSoalSternbergEvent()),
              icon: const Icon(Icons.arrow_back_ios_rounded, size: 14),
              label: const Text('Kembali'),
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),

          if (!state.isFirst) const SizedBox(width: 12),

          // Tombol lanjut / submit
          Expanded(
            child: state.isLast
                ? ElevatedButton.icon(
                    onPressed: state.semuaDijawab && !state.isSubmitting
                        ? () => bloc
                            .add(SubmitSternbergEvent(mahasiswaId: mahasiswaId))
                        : null,
                    icon: state.isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.check_circle_outline_rounded,
                            size: 18),
                    label: Text(
                      state.isSubmitting ? 'Menyimpan...' : 'Selesai & Simpan',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: state.semuaDijawab ? color : Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: state.jawabanSaat != null
                        ? () => bloc.add(NextSoalSternbergEvent())
                        : null,
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    label: const Text('Lanjut',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade200,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Tile Pilihan ─────────────────────────────────────────────────────────────
class _PilihanTile extends StatelessWidget {
  final String huruf;
  final String teks;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _PilihanTile({
    required this.huruf,
    required this.teks,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE0E0E0),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: color.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ]
              : [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 1))
                ],
        ),
        child: Row(
          children: [
            // Circle huruf
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected ? color : const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                huruf,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : const Color(0xFF757575),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                teks,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? color : const Color(0xFF1A1A2E),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  height: 1.4,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: color, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Loading & Error Views ────────────────────────────────────────────────────
class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF8F7FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF6A1B9A)),
            SizedBox(height: 16),
            Text('Memuat soal Sternberg...',
                style: TextStyle(color: Color(0xFF757575))),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded,
                  size: 64, color: Color(0xFFBDBDBD)),
              const SizedBox(height: 16),
              const Text('Gagal memuat soal',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E))),
              const SizedBox(height: 8),
              Text(message,
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(color: Color(0xFF757575), fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
