import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/core/di/injection.dart';
import 'package:karirku/presentation/test/riasec/riasec_screen.dart';
import 'package:karirku/presentation/test/sternberg/sternberg_screen.dart';
import 'package:karirku/presentation/test/disc/disc_screen.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_bloc.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_event.dart';
import 'package:karirku/presentation/home/home_controller.dart';
import 'package:karirku/presentation/rekomendasi/hasil_rekomendasi_screen.dart';

enum TahapTes { riasec, sternberg, disc, selesai }

class TesFlowScreen extends StatefulWidget {
  const TesFlowScreen({super.key});

  @override
  State<TesFlowScreen> createState() => _TesFlowScreenState();
}

class _TesFlowScreenState extends State<TesFlowScreen> {
  TahapTes _tahap = TahapTes.riasec;
  final HomeController _homeController = HomeController();

  Future<void> _logAktivitas({
    required String title,
    required String subtitle,
    required String badge,
    required String iconEmoji,
  }) async {
    try {
      await _homeController.logActivity(
        title: title,
        subtitle: subtitle,
        badge: badge,
        iconEmoji: iconEmoji,
      );
    } catch (e, st) {
      // CATATAN PERBAIKAN: sebelumnya kalau logActivity() gagal/exception
      // (mis. permission Firestore, network), errornya tertelan diam-diam
      // di dalam async function ini dan Navigator.pushReplacement di
      // pemanggilnya jadi ikut nggak pernah jalan. Sekarang error di-catch
      // supaya kelihatan di console, TAPI tetap lanjut (jangan sampai
      // gagal log aktivitas menghalangi user pindah ke halaman berikutnya).
      debugPrint('⚠️ Gagal logActivity ($title): $e');
      debugPrint('$st');
    }
  }

  void _lanjutKeSternberg() async {
    debugPrint('▶️ RIASEC selesai, lanjut ke Sternberg...');
    await _logAktivitas(
      title: 'Tes RIASEC Selesai',
      subtitle: 'Minat & kepribadian vokasional',
      badge: 'Selesai',
      iconEmoji: '🧪',
    );
    if (mounted) setState(() => _tahap = TahapTes.sternberg);
  }

  void _lanjutKeDisc() async {
    debugPrint('▶️ Sternberg selesai, lanjut ke DISC...');
    await _logAktivitas(
      title: 'Tes Sternberg STAT Selesai',
      subtitle: 'Gaya berpikir analitis, kreatif & praktis',
      badge: 'Selesai',
      iconEmoji: '🧠',
    );
    if (mounted) setState(() => _tahap = TahapTes.disc);
  }

  void _lanjutKeRekomendasi() async {
    debugPrint('▶️ DISC selesai, mulai proses ke halaman rekomendasi...');
    try {
      await _logAktivitas(
        title: 'Tes DISC Selesai',
        subtitle: 'Profil perilaku & kepribadian',
        badge: 'Selesai',
        iconEmoji: '🎯',
      );
      debugPrint('✅ logActivity DISC selesai, cek mounted...');
      if (!mounted) {
        debugPrint('⚠️ Widget sudah unmounted, batal navigasi.');
        return;
      }
      debugPrint('➡️ Navigasi ke HasilRekomendasiScreen...');
      // TODO: kalau `jenjangUser` mahasiswa disimpan di collection users
      // (field `jenjang`), ambil dari sana dan pass ke sini, bukan default
      // hardcode "S1".
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HasilRekomendasiScreen(jenjangUser: 'S1'),
        ),
      );
    } catch (e, st) {
      // Kalau ternyata ada exception yang sebelumnya diam-diam gagal
      // (mis. error tak terduga sebelum sempat navigasi), sekarang
      // kelihatan jelas lewat SnackBar + console, bukan diam total.
      debugPrint('❌ Error saat _lanjutKeRekomendasi: $e');
      debugPrint('$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat rekomendasi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_tahap) {
      case TahapTes.riasec:
        return BlocProvider(
          create: (_) => getIt<RiasecBloc>()..add(LoadSoalRiasecEvent()),
          child: TesRiasecPage(onSelesai: _lanjutKeSternberg),
        );
      case TahapTes.sternberg:
        return SternbergScreen(onSelesai: _lanjutKeDisc);
      case TahapTes.disc:
        return DiscScreen(onSelesai: _lanjutKeRekomendasi);
      case TahapTes.selesai:
        // Tidak dipakai lagi karena DISC langsung navigate ke rekomendasi
        return const HasilRekomendasiScreen(jenjangUser: 'S1');
    }
  }
}
