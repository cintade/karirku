import 'package:flutter/material.dart';
import 'package:karirku/data/models/test/disc_model.dart';

const Map<String, Color> _discColor = {
  'D': Color(0xFFE53935),
  'I': Color(0xFFFF9800),
  'S': Color(0xFF43A047),
  'C': Color(0xFF1E88E5),
};
const Map<String, String> _discLabel = {
  'D': 'Dominance',
  'I': 'Influence',
  'S': 'Steadiness',
  'C': 'Conscientiousness',
};
const Map<String, String> _discDeskripsiSingkat = {
  'D': 'Tegas, berorientasi hasil, suka tantangan & kendali.',
  'I': 'Antusias, optimis, komunikatif, suka mempengaruhi.',
  'S': 'Sabar, setia, konsisten, suka stabilitas & kerjasama.',
  'C': 'Teliti, analitis, sistematis, suka akurasi & kualitas.',
};

class HasilDiscScreen extends StatelessWidget {
  final HasilDiscModel hasil;
  final VoidCallback onLanjut;
  final VoidCallback? onUlangi;

  const HasilDiscScreen({
    super.key,
    required this.hasil,
    required this.onLanjut,
    this.onUlangi,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = hasil.skorMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final dominan = hasil.tipeDominan;
    final dominanColor = _discColor[dominan] ?? const Color(0xFF1A237E);
    final dominanLabel = _discLabel[dominan] ?? dominan;
    final maxSkor = sorted.first.value;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Header (gaya sama dengan HasilRiasecScreen) ──
              _buildHeader(dominan, dominanLabel, dominanColor),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                child: Column(
                  children: [
                    // ── Card skor 4 dimensi ──
                    _buildSkorCard(sorted, maxSkor),
                    const SizedBox(height: 20),

                    // ── 4 Badge bulat ──
                    _buildBadges(sorted),
                    const SizedBox(height: 20),

                    // ── Card deskripsi dominan ──
                    _buildDeskripsiCard(dominan, dominanLabel, dominanColor),
                    const SizedBox(height: 24),

                    // ── Tombol ──
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onLanjut,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A1A2E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Lihat Rekomendasi Karir →',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15)),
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
  Widget _buildHeader(String dominan, String dominanLabel, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withOpacity(0.75)],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Text(
            'TIPE KEPRIBADIAN DOMINAN',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            dominan,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dominanLabel,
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

  // ─── CARD SKOR 4 DIMENSI ──────────────────────────────────────────────────
  Widget _buildSkorCard(List<MapEntry<String, int>> sorted, int maxSkor) {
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
            'PROFIL SKOR 4 DIMENSI DISC',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF9E9E9E),
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          ...sorted.map((e) {
            final color = _discColor[e.key] ?? Colors.grey;
            final label = _discLabel[e.key] ?? e.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 130,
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
                        value: maxSkor > 0 ? e.value / maxSkor : 0,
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

  // ─── 4 BADGE BULAT ────────────────────────────────────────────────────────
  Widget _buildBadges(List<MapEntry<String, int>> sorted) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: sorted.map((e) {
        final color = _discColor[e.key] ?? Colors.grey;
        final label = _discLabel[e.key] ?? e.key;
        return Column(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(e.key,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                  Text('${e.value}',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.85), fontSize: 10)),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(label.split(' ').first,
                style: const TextStyle(fontSize: 9, color: Color(0xFF9E9E9E))),
          ],
        );
      }).toList(),
    );
  }

  // ─── CARD DESKRIPSI ───────────────────────────────────────────────────────
  Widget _buildDeskripsiCard(String dominan, String dominanLabel, Color color) {
    final deskripsiSingkat = _discDeskripsiSingkat[dominan] ?? '';
    // Pakai deskripsi dari Firestore kalau ada, fallback ke deskripsi singkat
    final deskripsiTampil =
        hasil.deskripsi.isNotEmpty ? hasil.deskripsi : deskripsiSingkat;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profil Kepribadian Kamu — $dominanLabel',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            deskripsiTampil,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF424242),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
