import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_bloc.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_event.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_state.dart';
import 'package:karirku/presentation/test/riasec/hasil_riasec_screen.dart';
import 'widgets/progress_header_widget.dart';
import 'widgets/paired_comparison_widget.dart';
import 'widgets/likert_scale_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TesRiasecPage extends StatelessWidget {
  final VoidCallback? onSelesai;
  const TesRiasecPage({super.key, this.onSelesai});

  @override
  Widget build(BuildContext context) {
    final mahasiswaId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<RiasecBloc, RiasecState>(
        listener: (context, state) {
          if (state is RiasecError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
          if (state is RiasecSubmitted) {
            _showHasilDialog(context, state);
          }
        },
        builder: (context, state) {
          if (state is RiasecLoading) {
            return const _LoadingView();
          }
          if (state is RiasecLoaded) {
            return _RiasecContent(state: state, mahasiswaId: mahasiswaId);
          }
          if (state is RiasecError) {
            return _ErrorView(
              message: state.message,
              onRetry: () =>
                  context.read<RiasecBloc>().add(LoadSoalRiasecEvent()),
            );
          }
          return const _LoadingView();
        },
      ),
    );
  }

  void _showHasilDialog(BuildContext context, RiasecSubmitted state) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HasilRiasecScreen(
          hasilSkor: state.hasilSkor,
          onLanjut: () {
            Navigator.pop(context); // tutup hasil RIASEC
            onSelesai?.call(); // lanjut ke Sternberg di TesFlowScreen
          },
          // Tombol "Lihat Rekomendasi Karir" di _HasilAkhirScreen
          // sudah di-handle di tes_flow_screen.dart
        ),
      ),
    );
  }

  String _getDimensiName(String type) {
    const map = {
      'R': 'Realistic',
      'I': 'Investigative',
      'A': 'Artistic',
      'S': 'Social',
      'E': 'Enterprising',
      'C': 'Conventional',
    };
    return map[type] ?? type;
  }
}

// ============================================================
// Widget utama konten tes
// ============================================================
class _RiasecContent extends StatelessWidget {
  final RiasecLoaded state;
  final String mahasiswaId;

  const _RiasecContent({required this.state, required this.mahasiswaId});

  @override
  Widget build(BuildContext context) {
    final soal = state.currentSoal;

    return SafeArea(
      child: Column(
        children: [
          // Header + progress
          ProgressHeaderWidget(
            currentIndex: state.currentOverallIndex + 1,
            totalSoal: state.totalSoal,
            isLikertSection: state.isLikertSection,
            onBack: () {
              if (state.currentOverallIndex == 0) {
                Navigator.maybePop(context);
              } else {
                context.read<RiasecBloc>().add(PreviousQuestionEvent());
              }
            },
          ),

          // Konten soal (scrollable)
          Expanded(
            child: SingleChildScrollView(
              child: soal == null
                  ? const Center(child: Text('Soal tidak ditemukan'))
                  : state.isLikertSection
                      ? LikertScaleWidget(
                          soalList: state.soalLikert,
                          startIndex: state.currentIndex,
                          soalPerPage: 1, // 1 soal per halaman di likert
                          jawaban: state.jawaban,
                        )
                      : PairedComparisonWidget(
                          soal: soal,
                          soalNumber: state.currentIndex + 1,
                          totalSoal: state.soalPaired.length,
                          jawaban: state.jawaban,
                        ),
            ),
          ),

          // Bottom navigation
          _BottomNavBar(state: state, mahasiswaId: mahasiswaId),
        ],
      ),
    );
  }
}

// ============================================================
// Bottom Navigation Bar
// ============================================================
class _BottomNavBar extends StatelessWidget {
  final RiasecLoaded state;
  final String mahasiswaId;

  const _BottomNavBar({required this.state, required this.mahasiswaId});

  @override
  Widget build(BuildContext context) {
    final bool isFirst = state.currentOverallIndex == 0;
    final bool isLast = state.isLastQuestion;
    final bool canProceed = state.currentSoalAnswered;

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
          // Tombol Sebelumnya
          if (!isFirst)
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    context.read<RiasecBloc>().add(PreviousQuestionEvent()),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_back_ios, size: 14),
                    SizedBox(width: 4),
                    Text('Sebelumnya',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),

          if (!isFirst) const SizedBox(width: 12),

          // Tombol Selanjutnya / Submit
          Expanded(
            flex: isFirst ? 1 : 1,
            child: ElevatedButton(
              onPressed: canProceed
                  ? () {
                      if (isLast) {
                        _showSubmitConfirm(context);
                      } else {
                        context.read<RiasecBloc>().add(NextQuestionEvent());
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.primaryLight,
                disabledForegroundColor: AppColors.primary.withOpacity(0.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: canProceed ? 2 : 0,
              ),
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isLast ? 'Selesai & Lihat Hasil' : 'Selanjutnya',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (!isLast) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward_ios, size: 14),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSubmitConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Submit',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
            'Pastikan semua jawaban sudah terisi. Kamu tidak bisa mengubah jawaban setelah submit.'),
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
              context.read<RiasecBloc>().add(
                    SubmitRiasecEvent(mahasiswaId: mahasiswaId),
                  );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Loading View
// ============================================================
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
            'Memuat soal RIASEC...',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Error View
// ============================================================
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded,
                size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat soal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
