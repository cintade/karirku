import 'package:flutter/material.dart';
import 'package:karirku/data/models/mapping/mata_kuliah_model.dart';
import 'package:karirku/data/models/mapping/mapping_result_models.dart';
import 'package:karirku/core/services/mapping_service.dart';
import 'package:karirku/presentation/home/home_screen.dart';
import 'package:karirku/presentation/mapping/mapping_home_screen.dart';
import 'karir_to_mk_result_screen.dart';
import 'mk_to_karir_select_screen.dart';

class MkToKarirResultScreen extends StatefulWidget {
  final List<MataKuliah> mkDipilih;
  const MkToKarirResultScreen({super.key, required this.mkDipilih});

  @override
  State<MkToKarirResultScreen> createState() => _MkToKarirResultScreenState();
}

class _MkToKarirResultScreenState extends State<MkToKarirResultScreen> {
  final MappingService _service = MappingService();
  late Future<List<KarirMatchResult>> _future;

  List<String> get _mkNamaDipilih =>
      widget.mkDipilih.map((mk) => mk.mkNama).toList();

  @override
  void initState() {
    super.initState();
    _future = _service.hitungRekomendasiProfesi(_mkNamaDipilih);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FB),
      body: FutureBuilder<List<KarirMatchResult>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6A5AE0)),
            );
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }
          final hasil = snapshot.data ?? [];
          final top = hasil.isNotEmpty ? hasil.first : null;

          return Column(
            children: [
              // ── Stack: header + card mengapung ──────────────────────
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // Header gradient (dengan padding bawah ekstra untuk ruang card)
                  _buildHeader(hasil),

                  // Card putih mengapung di bawah header
                  if (top != null)
                    Positioned(
                      bottom: -52,
                      left: 20,
                      right: 20,
                      child: _buildKesiapanCard(top),
                    ),
                ],
              ),

              // Spacer untuk ruang card yang mengapung
              if (top != null) const SizedBox(height: 62),

              // ── List karir ──────────────────────────────────────────
              Expanded(
                child: hasil.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Belum ada profesi yang cocok.\nCoba pilih lebih banyak mata kuliah.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: hasil.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _buildKarirCard(hasil[i]),
                      ),
              ),

              _buildFooterButtons(),
            ],
          );
        },
      ),
    );
  }

  // ── HEADER gradient (tanpa card di dalamnya) ─────────────────────────────
  Widget _buildHeader(List<KarirMatchResult> hasil) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6A5AE0), Color(0xFF9B8EF5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          // padding bawah 64 = ruang setengah card mengapung
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 64),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.work_outline,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(height: 10),
              const Text(
                'Profesi Relevan Kamu',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Berdasarkan ${widget.mkDipilih.length} MK dipilih'
                '${hasil.isNotEmpty ? ' · ${hasil.length} segmen skill' : ''}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── CARD KESIAPAN mengapung ───────────────────────────────────────────────
  Widget _buildKesiapanCard(KarirMatchResult top) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Gauge lingkaran ungu
          SizedBox(
            width: 68,
            height: 68,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 68,
                  height: 68,
                  child: CircularProgressIndicator(
                    value: top.percent.clamp(0, 100) / 100,
                    strokeWidth: 7,
                    backgroundColor: const Color(0xFFEEEAFF),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Color(0xFF6A5AE0)),
                  ),
                ),
                Text(
                  '${top.percent.round()}%',
                  style: const TextStyle(
                    color: Color(0xFF6A5AE0),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // Teks kanan
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kesiapan Akademik untuk',
                  style: TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
                ),
                const SizedBox(height: 3),
                Text(
                  top.karir.nama,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${top.matchedTinggi} dari ${top.totalTinggi} MK inti terpenuhi. '
                  'Masih butuh Deep Learning & Big Data Analytics',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF757575),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── CARD KARIR ───────────────────────────────────────────────────────────
  Widget _buildKarirCard(KarirMatchResult r) {
    final Color statusColor;
    final String statusLabel;

    if (r.percent >= 70) {
      statusColor = const Color(0xFF1F9254);
      statusLabel = 'Cukup siap';
    } else if (r.percent >= 40) {
      statusColor = const Color(0xFFE07B00);
      statusLabel = 'Perlu pendalaman';
    } else {
      statusColor = const Color(0xFFCC3333);
      statusLabel = 'Perlu peningkatan';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFF0EEFF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(r.karir.emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.karir.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text('Kesiapan\nAkademik',
                    style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: r.percent.clamp(0, 100) / 100,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFF0F0F5),
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${r.percent.round()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 10,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => KarirToMkResultScreen(
                      karir: r.karir,
                      mkSudahDiambil: _mkNamaDipilih,
                    ),
                  ),
                ),
                child: const Text(
                  'Detail →',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6A5AE0),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── FOOTER ───────────────────────────────────────────────────────────────
  Widget _buildFooterButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (route) => false,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6A5AE0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: const Text('Selesai',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MkToKarirSelectScreen()),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF6A5AE0),
                  side: const BorderSide(color: Color(0xFF6A5AE0)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Tambah / Ubah MK',
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
