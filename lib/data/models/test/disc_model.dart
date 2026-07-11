import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Enum Dimensi DISC ────────────────────────────────────────────────────────
enum DimensiDisc {
  D('D', 'Dominance', '🔴'),
  I('I', 'Influence', '🟠'),
  S('S', 'Steadiness', '🟢'),
  C('C', 'Conscientiousness', '🔵');

  final String kode;
  final String label;
  final String emoji;
  const DimensiDisc(this.kode, this.label, this.emoji);

  static DimensiDisc fromString(String? val) {
    return DimensiDisc.values.firstWhere(
      (e) => e.kode == val?.toUpperCase(),
      orElse: () => DimensiDisc.D,
    );
  }
}

// ─── Model Kata Sifat (1 pilihan dalam soal) ──────────────────────────────────
class KataSifat {
  final String dimensi; // "D"/"I"/"S"/"C"
  final String teks;

  const KataSifat({required this.dimensi, required this.teks});

  factory KataSifat.fromMap(Map<String, dynamic> m) {
    return KataSifat(
      dimensi: m['dimensi'] ?? '',
      teks: m['teks'] ?? '',
    );
  }
}

// ─── Model Soal DISC (dari Firestore collection: soal_disc) ───────────────────
// Fields sesuai data web admin: no, kataSifat (array of {dimensi, teks})
class SoalDiscModel {
  final String docId;
  final int no;
  final List<KataSifat> kataSifat; // selalu 4 item (D, I, S, C)

  const SoalDiscModel({
    required this.docId,
    required this.no,
    required this.kataSifat,
  });

  factory SoalDiscModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final raw = (d['kataSifat'] as List<dynamic>? ?? []);
    return SoalDiscModel(
      docId: doc.id,
      no: (d['no'] as num?)?.toInt() ?? 0,
      kataSifat:
          raw.map((e) => KataSifat.fromMap(e as Map<String, dynamic>)).toList(),
    );
  }
}

// ─── Model Jawaban DISC per soal ──────────────────────────────────────────────
// User memilih 1 Most dan 1 Least dari 4 kata sifat
class JawabanDiscSoal {
  final String? mostDimensi; // dimensi kata yang dipilih Most
  final String? leastDimensi; // dimensi kata yang dipilih Least

  const JawabanDiscSoal({this.mostDimensi, this.leastDimensi});

  bool get sudahLengkap => mostDimensi != null && leastDimensi != null;

  JawabanDiscSoal copyWith({String? mostDimensi, String? leastDimensi}) {
    return JawabanDiscSoal(
      mostDimensi: mostDimensi ?? this.mostDimensi,
      leastDimensi: leastDimensi ?? this.leastDimensi,
    );
  }
}

// ─── Model Jawaban DISC (disimpan ke Firestore collection: jawaban_disc) ──────
// Fields sesuai ERD: jawaban_id, mahasiswa_id, soal_id,
//                     pilihan_most, pilihan_least, skor_D/I/S/C, tanggal_pengerjaan
class JawabanDiscModel {
  final String? jawabanId;
  final String mahasiswaId;
  final String soalId;
  final String pilihanMost; // dimensi pilihan Most, contoh "D"
  final String pilihanLeast; // dimensi pilihan Least, contoh "C"
  final int skorD;
  final int skorI;
  final int skorS;
  final int skorC;
  final DateTime? tanggalPengerjaan;

  const JawabanDiscModel({
    this.jawabanId,
    required this.mahasiswaId,
    required this.soalId,
    required this.pilihanMost,
    required this.pilihanLeast,
    required this.skorD,
    required this.skorI,
    required this.skorS,
    required this.skorC,
    this.tanggalPengerjaan,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'mahasiswa_id': mahasiswaId,
      'soal_id': soalId,
      'pilihan_most': pilihanMost,
      'pilihan_least': pilihanLeast,
      'skor_D': skorD,
      'skor_I': skorI,
      'skor_S': skorS,
      'skor_C': skorC,
      'tanggal_pengerjaan': tanggalPengerjaan != null
          ? Timestamp.fromDate(tanggalPengerjaan!)
          : FieldValue.serverTimestamp(),
    };
  }
}

// ─── Model Hasil DISC (disimpan ke Firestore collection: hasil_disc) ──────────
// Fields sesuai ERD: hasil_id, mahasiswa_id, skor_D/I/S/C,
//                     tipe_dominan, deskripsi, tanggal_tes
class HasilDiscModel {
  final String? hasilId;
  final String mahasiswaId;
  final int skorD;
  final int skorI;
  final int skorS;
  final int skorC;
  final String tipeDominan; // "D"/"I"/"S"/"C"
  final String deskripsi;
  final DateTime? tanggalTes;

  const HasilDiscModel({
    this.hasilId,
    required this.mahasiswaId,
    required this.skorD,
    required this.skorI,
    required this.skorS,
    required this.skorC,
    required this.tipeDominan,
    required this.deskripsi,
    this.tanggalTes,
  });

  // Map skor 4 dimensi (untuk tampilan)
  Map<String, int> get skorMap => {
        'D': skorD,
        'I': skorI,
        'S': skorS,
        'C': skorC,
      };

  factory HasilDiscModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return HasilDiscModel(
      hasilId: doc.id,
      mahasiswaId: d['mahasiswa_id'] ?? '',
      skorD: (d['skor_D'] as num?)?.toInt() ?? 0,
      skorI: (d['skor_I'] as num?)?.toInt() ?? 0,
      skorS: (d['skor_S'] as num?)?.toInt() ?? 0,
      skorC: (d['skor_C'] as num?)?.toInt() ?? 0,
      tipeDominan: d['tipe_dominan'] ?? '',
      deskripsi: d['deskripsi'] ?? '',
      tanggalTes: (d['tanggal_tes'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mahasiswa_id': mahasiswaId,
      'skor_D': skorD,
      'skor_I': skorI,
      'skor_S': skorS,
      'skor_C': skorC,
      'tipe_dominan': tipeDominan,
      'deskripsi': deskripsi,
      'tanggal_tes': tanggalTes != null
          ? Timestamp.fromDate(tanggalTes!)
          : FieldValue.serverTimestamp(),
    };
  }
}
