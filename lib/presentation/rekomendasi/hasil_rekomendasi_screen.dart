import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'rekomendasi_karir_data.dart';
import 'rekomendasi_karir_engine.dart';
import 'package:karirku/presentation/roadmap/roadmap_screen.dart';

/// Screen ini dipanggil setelah mahasiswa selesai mengerjakan seluruh tes
/// (RIASEC, DISC, Sternberg). Contoh navigasi dari screen tes terakhir:
///
///   Navigator.pushReplacement(context, MaterialPageRoute(
///     builder: (_) => const HasilRekomendasiScreen(jenjangUser: 'S1'),
///   ));
class HasilRekomendasiScreen extends StatefulWidget {
  final String jenjangUser; // ambil dari profil user, mis. "S1"
  const HasilRekomendasiScreen({super.key, this.jenjangUser = 'S1'});

  @override
  State<HasilRekomendasiScreen> createState() => _HasilRekomendasiScreenState();
}

class _HasilRekomendasiScreenState extends State<HasilRekomendasiScreen> {
  final _repo = RekomendasiKarirRepository();
  late final _engine = RekomendasiKarirEngine(_repo);
  late Future<List<RekomendasiKarirItem>> _future;
  HasilRiasec? _riasec;
  HasilDisc? _disc;
  HasilSternberg? _stern;

  @override
  void initState() {
    super.initState();
    _future = _load(forceHitungUlang: false);
  }

  Future<List<RekomendasiKarirItem>> _load(
      {required bool forceHitungUlang}) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    _riasec = await _repo.getHasilRiasec(uid);
    _disc = await _repo.getHasilDisc(uid);
    _stern = await _repo.getHasilSternberg(uid);

    // Kalau sudah pernah dihitung sebelumnya DAN tidak diminta hitung ulang,
    // pakai yang tersimpan dulu supaya tidak hitung ulang tiap buka halaman.
    if (!forceHitungUlang) {
      final tersimpan = await _repo.getRekomendasiTersimpan(uid);
      if (tersimpan != null && tersimpan.isNotEmpty) {
        return tersimpan;
      }
    }

    return _engine.prosesRekomendasi(
      uid: uid,
      jenjangUser: widget.jenjangUser,
    );
  }

  void _muatUlang({bool forceHitungUlang = false}) {
    setState(() {
      _future = _load(forceHitungUlang: forceHitungUlang);
    });
  }

  /// Buka screen Roadmap mahasiswa.
  /// (Sebelumnya tombol ini membuka Data Akademik — kalau nanti Data
  /// Akademik masih perlu diakses dari tempat lain, fungsi lama bisa
  /// dipindah ke sana. Kalau AkademikScreen sudah tidak dipakai sama
  /// sekali di screen ini, import-nya di atas boleh dihapus.)
  void _bukaRoadmap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RoadmapMobileScreen(),
      ),
    );
  }

  Future<void> _salinRingkasan(List<RekomendasiKarirItem> hasil) async {
    final buffer = StringBuffer()
      ..writeln('🏆 Hasil Rekomendasi Karier Saya')
      ..writeln('RIASEC: ${_riasec?.tipeDominan ?? '-'} · '
          'DISC: ${_disc?.tipeDominan ?? '-'} · '
          'Bakat: ${_stern?.dominan ?? '-'}')
      ..writeln();
    for (var i = 0; i < hasil.length; i++) {
      final h = hasil[i];
      buffer.writeln(
          '${i + 1}. ${h.emoji} ${h.namaKarir} — ${h.skorAkhir.round()}% cocok');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ringkasan disalin ke clipboard ✓')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5FA),
      body: FutureBuilder<List<RekomendasiKarirItem>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Menghitung rekomendasi karier terbaik untukmu...',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.grey)),
                  ],
                ),
              ),
            );
          }
          if (snap.hasError) {
            return _ErrorView(
              message: snap.error.toString(),
              onRetry: () => _muatUlang(forceHitungUlang: false),
            );
          }

          final hasil = snap.data ?? [];
          return RefreshIndicator(
            onRefresh: () async => _muatUlang(forceHitungUlang: true),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                children: [
                  const _HeaderTrophy(),
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          _RingkasanProfilCard(
                            riasec: _riasec,
                            disc: _disc,
                            stern: _stern,
                          ),
                          const SizedBox(height: 16),
                          _TopRekomendasiSection(hasil: hasil),
                          const SizedBox(height: 20),
                          _buildButtons(context, hasil),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildButtons(BuildContext context, List<RekomendasiKarirItem> hasil) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _bukaRoadmap,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5B6EF5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Lihat Roadmap →',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: hasil.isEmpty ? null : () => _salinRingkasan(hasil),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF5B6EF5),
              side: const BorderSide(color: Color(0xFFDDDDEE)),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Simpan & Bagikan Profil',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

// ─── Header dengan trofi (gradient hijau-biru) ───────────────────────────────
class _HeaderTrophy extends StatelessWidget {
  const _HeaderTrophy();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 70),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16A085), Color(0xFF2E86DE)],
        ),
      ),
      child: const Column(
        children: [
          Text('🏆', style: TextStyle(fontSize: 44)),
          SizedBox(height: 12),
          Text('Hasil Tesmu Sudah Siap!',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700)),
          SizedBox(height: 6),
          Text('Berdasarkan hasil tes yang kamu jawab',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

// ─── Card Ringkasan Profil Tes ────────────────────────────────────────────────
class _RingkasanProfilCard extends StatelessWidget {
  final HasilRiasec? riasec;
  final HasilDisc? disc;
  final HasilSternberg? stern;
  const _RingkasanProfilCard({this.riasec, this.disc, this.stern});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ringkasan Profil Tes',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip('RIASEC: ${riasec?.tipeDominan ?? '-'}',
                  const Color(0xFFEDE7F6), const Color(0xFF5E35B1)),
              _chip('Bakat: ${stern?.dominan ?? '-'}', const Color(0xFFFFF3E0),
                  const Color(0xFFEF6C00)),
              _chip('DISC: ${disc?.tipeDominan ?? '-'}',
                  const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(text,
          style:
              TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

// ─── Card Top Rekomendasi Karier ──────────────────────────────────────────────
class _TopRekomendasiSection extends StatelessWidget {
  final List<RekomendasiKarirItem> hasil;
  const _TopRekomendasiSection({required this.hasil});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🏅', style: TextStyle(fontSize: 16)),
              SizedBox(width: 6),
              Text('Top Rekomendasi Karier',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 14),
          if (hasil.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('Belum ada rekomendasi')),
            )
          else
            ...hasil
                .asMap()
                .entries
                .map((e) => _KarirRankTile(rank: e.key + 1, item: e.value)),
        ],
      ),
    );
  }
}

class _KarirRankTile extends StatelessWidget {
  final int rank;
  final RekomendasiKarirItem item;
  const _KarirRankTile({required this.rank, required this.item});

  @override
  Widget build(BuildContext context) {
    final isTop = rank == 1;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isTop ? const Color(0xFFE3F2FD) : const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(12),
        border: isTop ? Border.all(color: const Color(0xFF64B5F6)) : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isTop ? const Color(0xFFFFB300) : Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
                child: Text('$rank',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12)),
              ),
              const SizedBox(width: 10),
              Text(item.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(item.namaKarir,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                        if (isTop) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3E0),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('⭐ TERBAIK',
                                style: TextStyle(
                                    fontSize: 9,
                                    color: Color(0xFFEF6C00),
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(item.labelKecocokan,
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF9E9E9E))),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${item.skorAkhir.round()}%',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: isTop
                              ? const Color(0xFF1565C0)
                              : const Color(0xFF424242))),
                  if (!isTop)
                    const Text('cocok',
                        style:
                            TextStyle(fontSize: 10, color: Color(0xFF9E9E9E))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Breakdown Profile Matching (psikologis) & SAW (akademik)
          Row(
            children: [
              Expanded(
                child: _breakdownBar(
                  label: 'Kecocokan Psikologis',
                  persen: item.skorProfileMatching,
                  color: const Color(0xFF5E35B1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _breakdownBar(
                  label: 'Kesiapan Akademik',
                  persen: item.persenKesiapanAkademik,
                  color: const Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _breakdownBar(
      {required String label, required double persen, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 9.5, color: Color(0xFF9E9E9E))),
            Text('${persen.round()}%',
                style: TextStyle(
                    fontSize: 9.5, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (persen / 100).clamp(0.0, 1.0),
            minHeight: 5,
            backgroundColor: color.withOpacity(0.15),
            color: color,
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  bool get _dataTesBelumLengkap => message.contains('belum lengkap');

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _dataTesBelumLengkap
                  ? Icons.assignment_late_outlined
                  : Icons.error_outline,
              size: 48,
              color: _dataTesBelumLengkap ? Colors.orange : Colors.redAccent,
            ),
            const SizedBox(height: 12),
            Text(
              _dataTesBelumLengkap
                  ? 'Tes Belum Lengkap'
                  : 'Gagal Memuat Rekomendasi',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 20),
            if (_dataTesBelumLengkap)
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B6EF5),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Kembali & Lengkapi Tes'),
              )
            else
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
              ),
          ],
        ),
      ),
    );
  }
}
