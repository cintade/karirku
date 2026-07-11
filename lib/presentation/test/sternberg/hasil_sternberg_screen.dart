import 'package:flutter/material.dart';

const Map<String, String> _kategoriLabel = {
  'analitis': 'Analitis',
  'kreatif': 'Kreatif',
  'praktis': 'Praktis',
};

const Map<String, String> _kategoriDeskripsiSkill = {
  'analitis':
      'Kemampuan berpikir kritis, evaluasi, dan penalaran logis-deduktif.',
  'kreatif':
      'Kemampuan menghasilkan ide baru, inovatif, dan menemukan pendekatan orisinal.',
  'praktis':
      'Kemampuan beradaptasi, menerapkan pengetahuan di dunia nyata, dan membaca situasi.',
};

const Map<String, Color> _kategoriColor = {
  'analitis': Color(0xFF6C63FF),
  'kreatif': Color(0xFFFF9F43),
  'praktis': Color(0xFF26C6DA),
};

/// Halaman Hasil Tes Sternberg (Triarchic, 9 subtes) — sesuai ERD `hasil_bakat`
///
/// [skorPerkategori] : skor rata-rata 3 dimensi besar, contoh
///   {'analitis': 75, 'kreatif': 68, 'praktis': 80}
/// [kategoriHasil] : kombinasi dominan dari 9 subtes, contoh "Praktis-Figural"
/// [deskripsiDominan] : deskripsi kombinasi dominan dari collection `bakat`
/// [skorPersubtes] : opsional, skor detail 9 subtes untuk ditampilkan sebagai rincian
class HasilSternbergScreen extends StatelessWidget {
  final Map<String, int> skorPerkategori;
  final String kategoriHasil;
  final String deskripsiDominan;
  final Map<String, int>? skorPersubtes;
  final VoidCallback onLanjut;
  final VoidCallback? onUlangi;

  const HasilSternbergScreen({
    super.key,
    required this.skorPerkategori,
    required this.kategoriHasil,
    required this.deskripsiDominan,
    this.skorPersubtes,
    required this.onLanjut,
    this.onUlangi,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = skorPerkategori.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final dimensiDominan = sorted.first.key;
    final dominanColor =
        _kategoriColor[dimensiDominan] ?? const Color(0xFF6C63FF);

    // kategoriHasil contoh "Praktis-Figural" -> pisahkan untuk tampilan judul
    final parts = kategoriHasil.split('-');
    final namaDimensi = parts.isNotEmpty ? parts[0] : kategoriHasil;
    final namaFormat = parts.length > 1 ? parts[1] : '';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F1FF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Header gradient (gaya sama dengan HasilRiasecScreen) ──
              _buildHeaderCard(namaDimensi, namaFormat, dominanColor),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                child: Column(
                  children: [
                    // ── Card 3 dimensi kecerdasan ──
                    _buildDimensiCard(sorted),
                    const SizedBox(height: 20),

                    // ── Card profil bakat (deskripsi kombinasi dominan) ──
                    _buildProfilCard(kategoriHasil, dominanColor),
                    const SizedBox(height: 24),

                    // ── Tombol aksi ──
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
                        child: const Text('Lanjut ke tes kepribadian →',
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

  // ─── HEADER (gaya sama dengan HasilRiasecScreen) ───────────────────────────
  Widget _buildHeaderCard(String namaDimensi, String namaFormat, Color color) {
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
            'PROFIL BAKAT TRIARCHIC',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            namaDimensi,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          if (namaFormat.isNotEmpty)
            Text(
              'Kecerdasan $namaDimensi Dominan · $namaFormat',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            Text(
              'Kecerdasan $namaDimensi Dominan',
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

  // ─── CARD 3 DIMENSI KECERDASAN ──────────────────────────────────────────────
  Widget _buildDimensiCard(List<MapEntry<String, int>> sorted) {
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
            'TIGA DIMENSI KECERDASAN STERNBERG',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF9E9E9E),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 16),
          ...sorted.map((e) {
            final label = _kategoriLabel[e.key] ?? e.key;
            final color = _kategoriColor[e.key] ?? Colors.grey;
            final skill = _kategoriDeskripsiSkill[e.key] ?? '';
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Kecerdasan $label',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      Text(
                        '${e.value} / 100',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: e.value / 100,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFF0F0F0),
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    skill,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF9E9E9E),
                      height: 1.4,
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

  // ─── CARD PROFIL BAKAT (deskripsi kombinasi dominan dari Firestore) ───────
  Widget _buildProfilCard(String kategoriHasil, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profil Bakat Kamu — $kategoriHasil',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            deskripsiDominan,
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
