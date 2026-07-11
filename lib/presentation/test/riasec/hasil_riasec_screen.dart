import 'package:flutter/material.dart';
import 'package:karirku/data/models/test/minat_model.dart';
import 'package:karirku/app/theme/app_colors.dart';

// ─── Mapping kode RIASEC ke label & emoji ─────────────────────────────────────
const Map<String, String> _riasecLabel = {
  'R': 'Realistic',
  'I': 'Investigative',
  'A': 'Artistic',
  'S': 'Social',
  'E': 'Enterprising',
  'C': 'Conventional',
};

const Map<String, Color> _riasecColor = {
  'R': Color(0xFF26C6DA), // cyan
  'I': Color(0xFF7C4DFF), // purple
  'A': Color(0xFFEC407A), // pink
  'S': Color(0xFF66BB6A), // green
  'E': Color(0xFFFFA726), // orange
  'C': Color(0xFFAB47BC), // violet
};

/// Halaman Hasil RIASEC — tampilkan skor 6 dimensi + deskripsi tipe dominan
/// dari Firestore collection `minat`.
///
/// [hasilSkor] : Map kode RIASEC -> skor, contoh {'R': 82, 'I': 71, ...}
/// [onLanjut]  : dipanggil saat tombol "Lanjut ke tes bakat" ditekan
class HasilRiasecScreen extends StatelessWidget {
  final Map<String, int> hasilSkor;
  final VoidCallback onLanjut;
  final VoidCallback? onUlangi;

  const HasilRiasecScreen({
    super.key,
    required this.hasilSkor,
    required this.onLanjut,
    this.onUlangi,
  });

  @override
  Widget build(BuildContext context) {
    // Urutkan dari skor tertinggi
    final sorted = hasilSkor.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final dominan1 = sorted[0]; // tertinggi
    final dominan2 = sorted[1]; // kedua tertinggi
    final kodeTipe = dominan1.key + dominan2.key; // contoh "IR"

    return Scaffold(
      backgroundColor: const Color(0xFFF4F1FF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Header gradient ──
              _buildHeader(kodeTipe, dominan1.key, dominan2.key),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                child: Column(
                  children: [
                    // ── Card profil skor 6 dimensi ──
                    _buildSkorCard(sorted),
                    const SizedBox(height: 20),

                    // ── 6 Badge bulat ──
                    _buildBadges(sorted),
                    const SizedBox(height: 20),

                    // ── Card deskripsi dari Firestore ──
                    // ✅ SESUDAH
                    buildDeskripsiCardGabungan(
                        kodeTipe, dominan1.key, dominan2.key, _riasecLabel),
                    const SizedBox(height: 24),

                    // ── Tombol aksi ──
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: onLanjut,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: AppColors.buttonGradient1,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              'Lanjut ke tes bakat →',
                              style: TextStyle(
                                color: AppColors.textWhite,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (onUlangi != null) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: onUlangi,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFDDDDDD)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Ulangi Tes',
                              style: TextStyle(color: Color(0xFF757575))),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── HEADER ───────────────────────────────────────────────────────────────
  Widget _buildHeader(String kodeTipe, String k1, String k2) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Text(
            'TIPE MINAT DOMINAN',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            kodeTipe,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_riasecLabel[k1]} · ${_riasecLabel[k2]}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ─── CARD SKOR 6 DIMENSI ────────────────────────────────────────────────────
  Widget _buildSkorCard(List<MapEntry<String, int>> sorted) {
    final maxSkor = sorted.first.value;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROFIL SKOR 6 DIMENSI',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF9E9E9E),
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          ...sorted.map((e) {
            final color = _riasecColor[e.key] ?? Colors.grey;
            final label = _riasecLabel[e.key] ?? e.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(
                      '$label (${e.key})',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF1A1A2E)),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: e.value / maxSkor,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFF0F0F0),
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${e.value}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── 6 BADGE BULAT ─────────────────────────────────────────────────────────
  Widget _buildBadges(List<MapEntry<String, int>> sorted) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: sorted.map((e) {
        final color = _riasecColor[e.key] ?? Colors.grey;
        final label = _riasecLabel[e.key] ?? e.key;
        return Column(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(e.key,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14)),
                  Text('${e.value}',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.85), fontSize: 9)),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(fontSize: 9, color: Color(0xFF9E9E9E))),
          ],
        );
      }).toList(),
    );
  }

  // ─── CARD DESKRIPSI (ambil dari Firestore collection `minat`) ──────────────
  Widget buildDeskripsiCardGabungan(
      String kodeTipe, String k1, String k2, Map<String, String> riasecLabel) {
    return FutureBuilder<List<MinatModel>>(
      future: MinatRepository().getMinatGabungan(
        k1,
        k2,
        riasecLabel[k1]!,
        riasecLabel[k2]!,
      ),
      builder: (context, snap) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFEDE9FE),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD8CFFE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apa artinya tipe $kodeTipe?',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 10),
              if (!snap.hasData)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                // Tampilkan 2 deskripsi terpisah, masing-masing dengan label hurufnya
                ...snap.data!.map((minat) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${minat.minatId} — ${minat.namaMinat}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6C63FF),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            minat.deskripsi,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF424242),
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }
}
