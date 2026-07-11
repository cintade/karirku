import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/presentation/test/disc/bloc/disc_bloc.dart';
import 'package:karirku/data/models/test/disc_model.dart';
import 'package:karirku/data/repositories/test/disc_repository.dart';
import 'hasil_disc_screen.dart';

// ─── Warna per dimensi DISC ───────────────────────────────────────────────────
const Map<String, Color> _discColor = {
  'D': Color(0xFFE53935), // merah
  'I': Color(0xFFFF9800), // oranye
  'S': Color(0xFF43A047), // hijau
  'C': Color(0xFF1E88E5), // biru
};
const Map<String, String> _discLabel = {
  'D': 'Dominance',
  'I': 'Influence',
  'S': 'Steadiness',
  'C': 'Conscientiousness',
};

class DiscScreen extends StatelessWidget {
  final VoidCallback? onSelesai;
  const DiscScreen({super.key, this.onSelesai});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return BlocProvider(
      create: (_) => DiscBloc(repository: DiscRepository())
        ..add(LoadDiscEvent(mahasiswaId: uid)),
      child: _DiscView(mahasiswaId: uid, onSelesai: onSelesai),
    );
  }
}

class _DiscView extends StatelessWidget {
  final String mahasiswaId;
  final VoidCallback? onSelesai;
  const _DiscView({required this.mahasiswaId, this.onSelesai});

  @override
  Widget build(BuildContext context) {
    // CATATAN PERBAIKAN BUG (sama persis kasusnya dengan sternberg_screen.dart):
    // Sebelumnya HasilDiscScreen ditampilkan lewat Navigator.push() di dalam
    // `listener`, sementara `builder` di bawahnya tidak punya case untuk
    // state DiscSubmitSuccess sehingga jatuh ke default (_LoadingView ->
    // "Memuat soal DISC..."). Waktu tombol "Lanjut ke rekomendasi" ditekan,
    // Navigator.pop() membuka lagi layar loading itu SEBELUM pindah ke
    // halaman rekomendasi, jadi kelihatan seperti "nyangkut" balik ke DISC.
    //
    // Perbaikannya: HasilDiscScreen sekarang jadi bagian dari `builder`
    // biasa (bukan route terpisah), jadi tidak ada lagi push/pop yang bisa
    // balapan dengan pindah ke halaman rekomendasi.
    return BlocConsumer<DiscBloc, DiscState>(
      listener: (context, state) {
        if (state is DiscError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: Colors.red,
          ));
        }
      },
      builder: (context, state) {
        if (state is DiscLoading) return const _LoadingView();
        if (state is DiscError) {
          return _ErrorView(
            message: state.message,
            onRetry: () => context.read<DiscBloc>().add(
                  LoadDiscEvent(mahasiswaId: mahasiswaId),
                ),
          );
        }
        if (state is DiscLoaded) {
          return _SoalView(state: state, mahasiswaId: mahasiswaId);
        }
        if (state is DiscSubmitSuccess) {
          return HasilDiscScreen(
            hasil: state.hasil,
            // Tidak perlu Navigator.pop() lagi karena HasilDiscScreen ini
            // bukan route yang di-push, jadi langsung panggil onSelesai
            // untuk memberi tahu TesFlowScreen supaya pindah ke halaman
            // hasil rekomendasi.
            onLanjut: () {
              debugPrint(
                  '🔵 Tombol "Lihat Rekomendasi Karir" ditekan di disc_screen.dart');
              debugPrint('🔵 onSelesai null? ${onSelesai == null}');
              onSelesai?.call();
            },
          );
        }
        return const _LoadingView();
      },
    );
  }
}

// ─── View Soal DISC ───────────────────────────────────────────────────────────
class _SoalView extends StatelessWidget {
  final DiscLoaded state;
  final String mahasiswaId;
  const _SoalView({required this.state, required this.mahasiswaId});

  static const _headerColor = Color(0xFF1A237E);
  // Warna aksen untuk badge counter & progress bar di header baru
  // (mengikuti referensi desain, hijau/teal seperti pada Sternberg
  // versi oranye).
  static const _progressColor = Color(0xFF2ECC87);

  @override
  Widget build(BuildContext context) {
    final soal = state.currentSoal;
    final bloc = context.read<DiscBloc>();
    final jwb = state.jawabanSaat;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            _buildHeader(context),

            // ── Progress bar ──
            _buildProgress(),

            // ── Konten soal ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Instruksi
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Soal ${soal.no}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9E9E9E),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Pilih kata yang PALING dan PALING TIDAK menggambarkan dirimu',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A2E),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Label M / L
                    Row(
                      children: [
                        const Spacer(),
                        _labelBadge('M', 'Most', const Color(0xFF43A047)),
                        const SizedBox(width: 8),
                        _labelBadge('L', 'Least', const Color(0xFFE53935)),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // 4 Kata Sifat
                    ...soal.kataSifat.map((kata) {
                      final isMost = jwb.mostDimensi == kata.dimensi;
                      final isLeast = jwb.leastDimensi == kata.dimensi;
                      final color = _discColor[kata.dimensi] ?? Colors.grey;

                      return _KataSifatCard(
                        kata: kata,
                        color: color,
                        isMost: isMost,
                        isLeast: isLeast,
                        onMost: () => bloc.add(PilihMostEvent(
                          soalId: soal.docId,
                          dimensi: kata.dimensi,
                        )),
                        onLeast: () => bloc.add(PilihLeastEvent(
                          soalId: soal.docId,
                          dimensi: kata.dimensi,
                        )),
                      );
                    }),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),

            // ── Bottom Navigation ──
            _buildBottomBar(context, bloc),
          ],
        ),
      ),
    );
  }

  // ── Header ala "Tes Kepribadian DISC" (mengikuti referensi desain) ──
  // Sama seperti header baru di Sternberg: putih polos, tombol back bulat
  // abu-abu, judul statis, dan badge "x/total" di kanan.
  Widget _buildHeader(BuildContext context) {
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
              'Tes Kepribadian DISC',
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
              color: _progressColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${state.currentIndex + 1}/${state.totalSoal}',
              style: const TextStyle(
                color: _progressColor,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Progress bar tipis di bawah header.
  Widget _buildProgress() {
    return Container(
      height: 4,
      color: const Color(0xFFEEEEEE),
      child: FractionallySizedBox(
        widthFactor: (state.currentIndex + 1) / state.totalSoal,
        alignment: Alignment.centerLeft,
        child: Container(color: _progressColor),
      ),
    );
  }

  Widget _labelBadge(String huruf, String label, Color color) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Text(huruf,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, DiscBloc bloc) {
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
          if (!state.isFirst)
            OutlinedButton.icon(
              onPressed: () => bloc.add(PrevSoalDiscEvent()),
              icon: const Icon(Icons.arrow_back_ios_rounded, size: 14),
              label: const Text('Kembali'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _headerColor,
                side: const BorderSide(color: Color(0xFF1A237E)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          if (!state.isFirst) const SizedBox(width: 12),
          Expanded(
            child: state.isLast
                ? ElevatedButton.icon(
                    onPressed: state.semuaDijawab && !state.isSubmitting
                        ? () => _showKonfirmasi(context, bloc)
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
                      state.isSubmitting
                          ? 'Menyimpan...'
                          : 'Selesai & Lihat Hasil',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          state.semuaDijawab ? _headerColor : Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: state.soalSaatSudahDijawab
                        ? () => bloc.add(NextSoalDiscEvent())
                        : null,
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    label: const Text('Lanjut',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _headerColor,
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

  void _showKonfirmasi(BuildContext context, DiscBloc bloc) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Submit',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Pastikan semua jawaban sudah terisi. '
            'Kamu tidak bisa mengubah jawaban setelah submit.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cek Lagi',
                style: TextStyle(color: Color(0xFF757575))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _headerColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              bloc.add(SubmitDiscEvent(mahasiswaId: mahasiswaId));
            },
            child: const Text('Ya, Submit',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─── Card Kata Sifat ──────────────────────────────────────────────────────────
class _KataSifatCard extends StatelessWidget {
  final KataSifat kata;
  final Color color;
  final bool isMost;
  final bool isLeast;
  final VoidCallback onMost;
  final VoidCallback onLeast;

  const _KataSifatCard({
    required this.kata,
    required this.color,
    required this.isMost,
    required this.isLeast,
    required this.onMost,
    required this.onLeast,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = isMost || isLeast;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.06) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? color : const Color(0xFFE0E0E0),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Badge dimensi
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Text(
              kata.dimensi,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Teks kata sifat
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kata.teks,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? color : const Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  _discLabel[kata.dimensi] ?? '',
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
          ),

          // Tombol M dan L
          Row(
            children: [
              _MlButton(
                huruf: 'M',
                color: const Color(0xFF43A047),
                isActive: isMost,
                onTap: onMost,
              ),
              const SizedBox(width: 8),
              _MlButton(
                huruf: 'L',
                color: const Color(0xFFE53935),
                isActive: isLeast,
                onTap: onLeast,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MlButton extends StatelessWidget {
  final String huruf;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  const _MlButton({
    required this.huruf,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? color : color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Text(
          huruf,
          style: TextStyle(
            color: isActive ? Colors.white : color,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ─── Loading & Error ─────────────────────────────────────────────────────────
class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF4F6FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF1A237E)),
            SizedBox(height: 16),
            Text('Memuat soal DISC...',
                style: TextStyle(color: Color(0xFF757575))),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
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
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
