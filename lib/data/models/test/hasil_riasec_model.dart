import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Model Hasil RIASEC (collection: hasil_riasec) ───────────────────────────
// Fields sesuai ERD:
//   hasil_id, mahasiswa_id, skor_R/I/A/S/E/C, tipe_dominan,
//   skor_pc (paired comparison), skor_likert, skor_gabungan,
//   deskripsi, tanggal_tes
class HasilRiasecModel {
  final String? hasilId; // docId, null jika belum disimpan
  final String mahasiswaId;

  // Skor mentah per dimensi (gabungan akhir, dipakai untuk tampilan utama)
  final int skorR;
  final int skorI;
  final int skorA;
  final int skorS;
  final int skorE;
  final int skorC;

  final String tipeDominan; // contoh "IC" (2 huruf skor tertinggi)
  final String deskripsi; // gabungan deskripsi 2 tipe dominan

  // Skor per metode (sebelum digabung)
  final Map<String, int> skorPc; // hasil dari paired comparison
  final Map<String, int> skorLikert; // hasil dari skala likert
  final Map<String, int> skorGabungan; // hasil akhir pc + likert

  final DateTime? tanggalTes;

  const HasilRiasecModel({
    this.hasilId,
    required this.mahasiswaId,
    required this.skorR,
    required this.skorI,
    required this.skorA,
    required this.skorS,
    required this.skorE,
    required this.skorC,
    required this.tipeDominan,
    required this.deskripsi,
    required this.skorPc,
    required this.skorLikert,
    required this.skorGabungan,
    this.tanggalTes,
  });

  // Map skor 6 dimensi — dipakai untuk tampilan chart/badge
  Map<String, int> get skorMap => {
        'R': skorR,
        'I': skorI,
        'A': skorA,
        'S': skorS,
        'E': skorE,
        'C': skorC,
      };

  factory HasilRiasecModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return HasilRiasecModel(
      hasilId: doc.id,
      mahasiswaId: d['mahasiswa_id'] ?? '',
      skorR: (d['skor_R'] as num?)?.toInt() ?? 0,
      skorI: (d['skor_I'] as num?)?.toInt() ?? 0,
      skorA: (d['skor_A'] as num?)?.toInt() ?? 0,
      skorS: (d['skor_S'] as num?)?.toInt() ?? 0,
      skorE: (d['skor_E'] as num?)?.toInt() ?? 0,
      skorC: (d['skor_C'] as num?)?.toInt() ?? 0,
      tipeDominan: d['tipe_dominan'] ?? '',
      deskripsi: d['deskripsi'] ?? '',
      skorPc: Map<String, int>.from(d['skor_pc'] ?? {}),
      skorLikert: Map<String, int>.from(d['skor_likert'] ?? {}),
      skorGabungan: Map<String, int>.from(d['skor_gabungan'] ?? {}),
      tanggalTes: (d['tanggal_tes'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mahasiswa_id': mahasiswaId,
      'skor_R': skorR,
      'skor_I': skorI,
      'skor_A': skorA,
      'skor_S': skorS,
      'skor_E': skorE,
      'skor_C': skorC,
      'tipe_dominan': tipeDominan,
      'deskripsi': deskripsi,
      'skor_pc': skorPc,
      'skor_likert': skorLikert,
      'skor_gabungan': skorGabungan,
      'tanggal_tes': tanggalTes != null
          ? Timestamp.fromDate(tanggalTes!)
          : FieldValue.serverTimestamp(),
    };
  }
}
