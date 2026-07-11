import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Enum Dimensi Sternberg ───────────────────────────────────────────────────
enum DimensiSternberg {
  analitis('analitis', 'Analitis', '🧠'),
  kreatif('kreatif', 'Kreatif', '💡'),
  praktis('praktis', 'Praktis', '⚙️');

  final String kode;
  final String label;
  final String emoji;
  const DimensiSternberg(this.kode, this.label, this.emoji);

  static DimensiSternberg fromString(String? val) {
    return DimensiSternberg.values.firstWhere(
      (e) => e.kode == val?.toLowerCase(),
      orElse: () => DimensiSternberg.analitis,
    );
  }
}

// ─── Model 1 Pilihan Jawaban ──────────────────────────────────────────────────
class PilihanSternberg {
  final String huruf; // "A"/"B"/"C"/"D"
  final String teks; // isi pilihan, contoh "62"

  const PilihanSternberg({required this.huruf, required this.teks});

  factory PilihanSternberg.fromMap(Map<String, dynamic> m) {
    return PilihanSternberg(
      huruf: m['huruf'] ?? '',
      teks: m['teks'] ?? '',
    );
  }
}

// ─── Model Soal Sternberg (dari Firestore, diinput admin) ─────────────────────
// Collection: soal_sternberg
// Fields sesuai web admin: dimensi, format, jawabanBenar, konteks, noPart,
//                            noSoal, pernyataan, pilihan (array of map)
class SoalSternbergModel {
  final String docId;
  final String dimensi; // "analitis"/"kreatif"/"praktis"
  final String format; // "kuantitatif"/"verbal"/"figural"/dll
  final String jawabanBenar; // "A"/"B"/"C"/"D"
  final String konteks; // penjelasan umum/instruksi soal
  final int noPart;
  final int noSoal;
  final String pernyataan; // pertanyaan/soal utama
  final String? gambarSoalUrl; // URL gambar soal (untuk soal figural)
  final List<PilihanSternberg> pilihan;

  const SoalSternbergModel({
    required this.docId,
    required this.dimensi,
    required this.format,
    required this.jawabanBenar,
    required this.konteks,
    required this.noPart,
    required this.noSoal,
    required this.pernyataan,
    this.gambarSoalUrl,
    required this.pilihan,
  });

  factory SoalSternbergModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final pilihanRaw = (d['pilihan'] as List<dynamic>? ?? []);
    return SoalSternbergModel(
      docId: doc.id,
      dimensi: d['dimensi'] ?? 'analitis',
      format: d['format'] ?? '',
      jawabanBenar: d['jawabanBenar'] ?? 'A',
      konteks: d['konteks'] ?? '',
      noPart: (d['noPart'] as num?)?.toInt() ?? 1,
      noSoal: (d['noSoal'] as num?)?.toInt() ?? 0,
      pernyataan: d['pernyataan'] ?? '',
      gambarSoalUrl: _convertDriveLink(d['gambarSoalUrl'] as String?),
      pilihan: pilihanRaw
          .map((p) => PilihanSternberg.fromMap(p as Map<String, dynamic>))
          .toList(),
    );
  }

  // Konversi link Google Drive "view" jadi direct-link gambar
  static String? _convertDriveLink(String? url) {
    if (url == null || url.isEmpty) return null;

    // Format: https://drive.google.com/file/d/{FILE_ID}/view?usp=...
    final regex = RegExp(r'drive\.google\.com/file/d/([a-zA-Z0-9_-]+)');
    final match = regex.firstMatch(url);
    if (match != null) {
      final fileId = match.group(1);
      return 'https://drive.google.com/uc?export=view&id=$fileId';
    }

    // Kalau bukan format Drive, kembalikan apa adanya (mungkin sudah direct link)
    return url;
  }

  // Helper: cari teks pilihan berdasarkan huruf
  String getTeksPilihan(String huruf) {
    return pilihan
        .firstWhere(
          (p) => p.huruf.toUpperCase() == huruf.toUpperCase(),
          orElse: () => const PilihanSternberg(huruf: '', teks: ''),
        )
        .teks;
  }

  // Bobot tetap 1 per soal (skor dihitung dari jumlah benar)
  int get bobot => 1;
}

// ─── Model Jawaban Sternberg (disimpan ke Firestore) ─────────────────────────
// Collection: jawaban_sternberg
class JawabanSternbergModel {
  final String? jawabanId;
  final String mahasiswaId;
  final String soalId; // docId soal_sternberg
  final int noPart;
  final int noSoal;
  final String dimensi;
  final String pilihan; // huruf yang dipilih user
  final bool benarSalah;
  final int skor;
  final DateTime? tanggalPengerjaan;

  const JawabanSternbergModel({
    this.jawabanId,
    required this.mahasiswaId,
    required this.soalId,
    required this.noPart,
    required this.noSoal,
    required this.dimensi,
    required this.pilihan,
    required this.benarSalah,
    required this.skor,
    this.tanggalPengerjaan,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'mahasiswa_id': mahasiswaId,
      'soal_id': soalId,
      'no_part': noPart,
      'no_soal': noSoal,
      'dimensi': dimensi,
      'pilihan': pilihan,
      'benar_salah': benarSalah,
      'skor': skor,
      'tanggal_pengerjaan': tanggalPengerjaan != null
          ? Timestamp.fromDate(tanggalPengerjaan!)
          : FieldValue.serverTimestamp(),
    };
  }
}

// ─── Hasil Perhitungan Sternberg ──────────────────────────────────────────────
class HasilSternberg {
  final int skorAnalitis;
  final int skorKreatif;
  final int skorPraktis;
  final int totalAnalitis; // jumlah soal analitis
  final int totalKreatif;
  final int totalPraktis;
  final DimensiSternberg dominan;

  const HasilSternberg({
    required this.skorAnalitis,
    required this.skorKreatif,
    required this.skorPraktis,
    required this.totalAnalitis,
    required this.totalKreatif,
    required this.totalPraktis,
    required this.dominan,
  });

  int get totalSkor => skorAnalitis + skorKreatif + skorPraktis;
  int get totalSoal => totalAnalitis + totalKreatif + totalPraktis;
}
