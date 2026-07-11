// ============================================================
// MATA KULIAH MODEL  (fixed)
// ============================================================
// Perubahan dari versi sebelumnya:
// 1. NilaiHuruf menyimpan NILAI TENGAH RANGE (nilaiTengah)
//    untuk SAW. Contoh: A → nilaiTengah = 90 (tengah 80-100)
//
// 2. MataKuliahDiambilModel menyimpan nilaiTengah + nilaiNormalisasi
//    nilaiNormalisasi = nilaiTengah / 100 → dipakai langsung di SAW
//    Rumus SAW: Σ(nilaiNormalisasi × bobot_per_MK) × 100
//
// 3. MataKuliahModel ditambah field `aktif` (bool) untuk filter
//    katalog MK di repository tanpa query Firestore yang memerlukan index.
//
// 4. fromFirestore sekarang menerima QueryDocumentSnapshot langsung
//    → tidak perlu pisah doc.data() + doc.id di pemanggil.
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';

// ─────────────────────────────────────────────
// Enum nilai huruf dengan nilai tengah range
// ─────────────────────────────────────────────
enum NilaiHuruf {
  a,
  aMinus,
  bPlus,
  b,
  bMinus,
  cPlus,
  c,
  d,
  e;

  /// Label yang ditampilkan di UI
  String get label {
    switch (this) {
      case NilaiHuruf.a:
        return 'A';
      case NilaiHuruf.aMinus:
        return 'A-';
      case NilaiHuruf.bPlus:
        return 'B+';
      case NilaiHuruf.b:
        return 'B';
      case NilaiHuruf.bMinus:
        return 'B-';
      case NilaiHuruf.cPlus:
        return 'C+';
      case NilaiHuruf.c:
        return 'C';
      case NilaiHuruf.d:
        return 'D';
      case NilaiHuruf.e:
        return 'E';
    }
  }

  // ── Nilai tengah dari range ──
  // A:   range 80-100   → tengah = 90
  // A-:  range 76-79.99 → tengah = 78
  // B+:  range 72-75.99 → tengah = 74
  // B:   range 68-71.99 → tengah = 70
  // B-:  range 64-67.99 → tengah = 66
  // C+:  range 60-63.99 → tengah = 62
  // C:   range 56-59.99 → tengah = 58
  // D:   range 45-55.99 → tengah = 50
  // E:   range  0-44.99 → tengah = 22
  double get nilaiTengah {
    switch (this) {
      case NilaiHuruf.a:
        return 90.0;
      case NilaiHuruf.aMinus:
        return 78.0;
      case NilaiHuruf.bPlus:
        return 74.0;
      case NilaiHuruf.b:
        return 70.0;
      case NilaiHuruf.bMinus:
        return 66.0;
      case NilaiHuruf.cPlus:
        return 62.0;
      case NilaiHuruf.c:
        return 58.0;
      case NilaiHuruf.d:
        return 50.0;
      case NilaiHuruf.e:
        return 22.0;
    }
  }

  /// Bobot IPK standar 4.0 (dipakai jika ada kebutuhan hitung IPK)
  double get bobotIPK {
    switch (this) {
      case NilaiHuruf.a:
        return 4.0;
      case NilaiHuruf.aMinus:
        return 3.7;
      case NilaiHuruf.bPlus:
        return 3.3;
      case NilaiHuruf.b:
        return 3.0;
      case NilaiHuruf.bMinus:
        return 2.7;
      case NilaiHuruf.cPlus:
        return 2.3;
      case NilaiHuruf.c:
        return 2.0;
      case NilaiHuruf.d:
        return 1.0;
      case NilaiHuruf.e:
        return 0.0;
    }
  }

  /// Normalisasi untuk SAW: nilaiTengah / 100
  double get nilaiNormalisasi => nilaiTengah / 100.0;

  /// Parse dari string label (untuk load dari Firestore)
  static NilaiHuruf fromLabel(String label) {
    return NilaiHuruf.values.firstWhere(
      (n) => n.label == label,
      orElse: () => NilaiHuruf.e,
    );
  }
}

// ─────────────────────────────────────────────
// Model katalog MK (dari koleksi mata_kuliah di Firestore)
// Diisi oleh admin, dipakai untuk dropdown pencarian
// ─────────────────────────────────────────────
class MataKuliahModel {
  final String id; // document ID Firestore
  final String kode; // contoh: "CS-301"
  final String nama; // contoh: "Basis Data"
  final int sks;
  final String kategori; // contoh: "Wajib", "Pilihan"
  final bool aktif; // FIX: field ini diperlukan oleh repository

  const MataKuliahModel({
    required this.id,
    required this.kode,
    required this.nama,
    required this.sks,
    required this.kategori,
    this.aktif = true, // default true agar aman
  });

  // FIX: terima QueryDocumentSnapshot langsung sehingga repository
  // cukup tulis MataKuliahModel.fromFirestore(doc) tanpa pisah data+id.
  factory MataKuliahModel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return MataKuliahModel(
      id: doc.id,
      kode: data['kode'] as String? ?? '',
      nama: data['nama'] as String? ?? '',
      sks: (data['sks'] as num?)?.toInt() ?? 0,
      kategori: data['kategori'] as String? ?? '',
      aktif: data['aktif'] as bool? ?? true, // default true = tetap muncul
    );
  }
}

// ─────────────────────────────────────────────
// Model MK yang sudah diambil mahasiswa
// Disimpan di: data_akademik/{uid}/mata_kuliah_diambil/{mkId}
// ─────────────────────────────────────────────
class MataKuliahDiambilModel {
  final String? id; // Firestore document ID (null jika belum disimpan)
  final String mahasiswaId;
  final String mataKuliahId; // referensi ke katalog MK
  final String kodeMataKuliah;
  final String namaMataKuliah;
  final int sks;
  final String nilaiHuruf; // "A", "B+", dst — label yang ditampilkan

  /// Nilai tengah dari range (0–100), dipakai untuk audit/display
  final double nilaiTengah;

  /// Nilai normalisasi untuk SAW: nilaiTengah / 100 (0.0–1.0)
  final double nilaiNormalisasi;

  /// Bobot total untuk hitung IPK: bobotIPK × sks
  /// FIX: ditambahkan getter agar hitungIPK() di repository tidak error
  double get bobotTotal {
    final enum_ = NilaiHuruf.fromLabel(nilaiHuruf);
    return enum_.bobotIPK * sks;
  }

  final String semester;

  const MataKuliahDiambilModel({
    this.id,
    required this.mahasiswaId,
    required this.mataKuliahId,
    required this.kodeMataKuliah,
    required this.namaMataKuliah,
    required this.sks,
    required this.nilaiHuruf,
    required this.nilaiTengah,
    required this.nilaiNormalisasi,
    this.semester = '',
  });

  /// Factory untuk buat model dari pilihan NilaiHuruf enum
  factory MataKuliahDiambilModel.dariPilihan({
    String? id,
    required String mahasiswaId,
    required String mataKuliahId,
    required String kodeMataKuliah,
    required String namaMataKuliah,
    required int sks,
    required NilaiHuruf nilai,
    String semester = '',
  }) {
    return MataKuliahDiambilModel(
      id: id,
      mahasiswaId: mahasiswaId,
      mataKuliahId: mataKuliahId,
      kodeMataKuliah: kodeMataKuliah,
      namaMataKuliah: namaMataKuliah,
      sks: sks,
      nilaiHuruf: nilai.label,
      nilaiTengah: nilai.nilaiTengah,
      nilaiNormalisasi: nilai.nilaiNormalisasi,
      semester: semester,
    );
  }

  // FIX: terima QueryDocumentSnapshot langsung — konsisten dengan MataKuliahModel
  factory MataKuliahDiambilModel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final nilaiHurufStr = data['nilaiHuruf'] as String? ?? '';
    final nilaiEnum = nilaiHurufStr.isNotEmpty
        ? NilaiHuruf.fromLabel(nilaiHurufStr)
        : NilaiHuruf.e;

    return MataKuliahDiambilModel(
      id: doc.id,
      mahasiswaId: data['mahasiswaId'] as String? ?? '',
      mataKuliahId: data['mataKuliahId'] as String? ?? '',
      kodeMataKuliah: data['kodeMataKuliah'] as String? ?? '',
      namaMataKuliah: data['namaMataKuliah'] as String? ?? '',
      sks: (data['sks'] as num?)?.toInt() ?? 0,
      nilaiHuruf: nilaiEnum.label,
      nilaiTengah:
          (data['nilaiTengah'] as num?)?.toDouble() ?? nilaiEnum.nilaiTengah,
      nilaiNormalisasi: (data['nilaiNormalisasi'] as num?)?.toDouble() ??
          nilaiEnum.nilaiNormalisasi,
      semester: data['semester'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mahasiswaId': mahasiswaId,
      'mataKuliahId': mataKuliahId,
      'kodeMataKuliah': kodeMataKuliah,
      'namaMataKuliah': namaMataKuliah,
      'sks': sks,
      'nilaiHuruf': nilaiHuruf,
      'nilaiTengah': nilaiTengah,
      'nilaiNormalisasi': nilaiNormalisasi,
      'semester': semester,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  MataKuliahDiambilModel copyWith({
    String? id,
    String? mahasiswaId,
    String? mataKuliahId,
    String? kodeMataKuliah,
    String? namaMataKuliah,
    int? sks,
    String? nilaiHuruf,
    double? nilaiTengah,
    double? nilaiNormalisasi,
    String? semester,
  }) {
    return MataKuliahDiambilModel(
      id: id ?? this.id,
      mahasiswaId: mahasiswaId ?? this.mahasiswaId,
      mataKuliahId: mataKuliahId ?? this.mataKuliahId,
      kodeMataKuliah: kodeMataKuliah ?? this.kodeMataKuliah,
      namaMataKuliah: namaMataKuliah ?? this.namaMataKuliah,
      sks: sks ?? this.sks,
      nilaiHuruf: nilaiHuruf ?? this.nilaiHuruf,
      nilaiTengah: nilaiTengah ?? this.nilaiTengah,
      nilaiNormalisasi: nilaiNormalisasi ?? this.nilaiNormalisasi,
      semester: semester ?? this.semester,
    );
  }
}
