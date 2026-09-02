// ============================================================
// SERTIFIKASI MODEL
// ============================================================
// Fitur BARU: pengisian sertifikat uji kompetensi (opsional).
// 5 skema tetap (bukan dari katalog Firestore, karena jumlahnya
// fixed) — beda pola dari MataKuliahModel yang diinput admin.
//
// Desain penting:
// - Field opsional: mahasiswa boleh tidak mengisi sama sekali.
// - Hanya skema yang SUDAH diisi user yang punya entry di Firestore
//   (bukan 5 entry default kosong).
// - nilaiNormalisasi = 1.0 kalau lulus, dipakai di hitungKesiapanSAW()
//   dengan cara yang SAMA seperti nilaiNormalisasi MataKuliahDiambilModel
//   (biar tidak terjadi double-normalisasi seperti bug hitungSaw() lama).
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';

// ─────────────────────────────────────────────
// 5 skema uji kompetensi Prodi TI
// ─────────────────────────────────────────────
enum SkemaSertifikasi {
  softwareEngineer,
  webDeveloper,
  networkDesigner,
  leadProgrammer,
  databaseProgrammer,
  lainnya; // BARU: skema di luar 5 skema resmi, nama bebas diisi user

  String get label {
    switch (this) {
      case SkemaSertifikasi.softwareEngineer:
        return 'Software Engineer';
      case SkemaSertifikasi.webDeveloper:
        return 'Web Developer';
      case SkemaSertifikasi.networkDesigner:
        return 'Network Designer';
      case SkemaSertifikasi.leadProgrammer:
        return 'Lead Programmer';
      case SkemaSertifikasi.databaseProgrammer:
        return 'Database Programmer';
      case SkemaSertifikasi.lainnya:
        return 'Lainnya';
    }
  }

  /// key yang dipakai sebagai document id / field di Firestore
  /// (stabil walau label berubah)
  String get key => name; // "softwareEngineer", dst — dari enum name bawaan

  static SkemaSertifikasi fromKey(String key) {
    return SkemaSertifikasi.values.firstWhere(
      (s) => s.key == key,
      orElse: () => SkemaSertifikasi.softwareEngineer,
    );
  }
}

// ─────────────────────────────────────────────
// Status kelulusan uji kompetensi
// ─────────────────────────────────────────────
enum StatusSertifikasi {
  belumUji,
  lulus,
  tidakLulus;

  String get label {
    switch (this) {
      case StatusSertifikasi.belumUji:
        return 'Belum Uji';
      case StatusSertifikasi.lulus:
        return 'Lulus';
      case StatusSertifikasi.tidakLulus:
        return 'Tidak Lulus';
    }
  }

  static StatusSertifikasi fromKey(String key) {
    return StatusSertifikasi.values.firstWhere(
      (s) => s.name == key,
      orElse: () => StatusSertifikasi.belumUji,
    );
  }
}

// ─────────────────────────────────────────────
// Model 1 entri sertifikasi yang diisi mahasiswa.
// Disimpan di: data_akademik/{uid}/sertifikasi_diambil/{skemaKey}
// document id = skema.key → otomatis cegah duplikat per skema.
// ─────────────────────────────────────────────
class SertifikasiDiambilModel {
  final String? id;
  final String mahasiswaId;
  final SkemaSertifikasi skema;
  final StatusSertifikasi status;

  /// Opsional — hanya relevan kalau status == lulus
  final DateTime? tanggalUji;
  final String? noSertifikat;

  /// BARU: hanya diisi kalau skema == SkemaSertifikasi.lainnya.
  /// Menyimpan nama skema versi bebas yang diketik user sendiri
  /// (mis. "Cyber Security Specialist" yang di luar 5 skema resmi).
  final String? namaSkemaLainnya;

  const SertifikasiDiambilModel({
    this.id,
    required this.mahasiswaId,
    required this.skema,
    required this.status,
    this.tanggalUji,
    this.noSertifikat,
    this.namaSkemaLainnya,
  });

  /// Label yang ditampilkan di UI — pakai namaSkemaLainnya kalau skema
  /// == lainnya dan sudah diisi, selain itu pakai skema.label seperti biasa.
  String get labelTampilan {
    if (skema == SkemaSertifikasi.lainnya &&
        (namaSkemaLainnya ?? '').trim().isNotEmpty) {
      return namaSkemaLainnya!.trim();
    }
    return skema.label;
  }

  /// Kontribusi ke SAW: 1.0 kalau lulus, selain itu tidak berkontribusi.
  /// "Tidak berkontribusi" berbeda dari "bernilai 0" — di
  /// hitungKesiapanSAW() entri ini akan DI-SKIP total (lihat repository),
  /// bukan dihitung sebagai nilai buruk. Ini yang membuat fitur ini
  /// benar-benar opsional/tidak menghukum yang belum ikut uji.
  double get nilaiNormalisasi => status == StatusSertifikasi.lulus ? 1.0 : 0.0;

  bool get sudahLulus => status == StatusSertifikasi.lulus;

  factory SertifikasiDiambilModel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final tglRaw = data['tanggalUji'];
    return SertifikasiDiambilModel(
      id: doc.id,
      mahasiswaId: data['mahasiswaId'] as String? ?? '',
      skema: SkemaSertifikasi.fromKey(data['skema'] as String? ?? ''),
      status: StatusSertifikasi.fromKey(data['status'] as String? ?? ''),
      tanggalUji: tglRaw is Timestamp ? tglRaw.toDate() : null,
      noSertifikat: data['noSertifikat'] as String?,
      namaSkemaLainnya: data['namaSkemaLainnya'] as String?, // BARU
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mahasiswaId': mahasiswaId,
      'skema': skema.key,
      'status': status.name,
      'tanggalUji': tanggalUji != null ? Timestamp.fromDate(tanggalUji!) : null,
      'noSertifikat': noSertifikat,
      'namaSkemaLainnya': namaSkemaLainnya, // BARU
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  SertifikasiDiambilModel copyWith({
    String? id,
    String? mahasiswaId,
    SkemaSertifikasi? skema,
    StatusSertifikasi? status,
    DateTime? tanggalUji,
    String? noSertifikat,
    String? namaSkemaLainnya,
    bool clearTanggal = false,
    bool clearNoSertifikat = false,
  }) {
    return SertifikasiDiambilModel(
      id: id ?? this.id,
      mahasiswaId: mahasiswaId ?? this.mahasiswaId,
      skema: skema ?? this.skema,
      status: status ?? this.status,
      tanggalUji: clearTanggal ? null : (tanggalUji ?? this.tanggalUji),
      noSertifikat:
          clearNoSertifikat ? null : (noSertifikat ?? this.noSertifikat),
      namaSkemaLainnya: namaSkemaLainnya ?? this.namaSkemaLainnya,
    );
  }
}

// ─────────────────────────────────────────────
// BARU: TOEFL — opsional, terpisah dari 5 skema uji kompetensi
// (bukan skema kompetensi teknis, tapi kemampuan bahasa Inggris).
// Disimpan sebagai SATU field di dokumen data_akademik/{uid}
// (bukan subkoleksi per-skema) karena sifatnya tunggal per mahasiswa,
// bukan berulang seperti sertifikasi.
// ─────────────────────────────────────────────
enum JenisTesToefl {
  itp,
  ibt,
  prediction;

  String get label {
    switch (this) {
      case JenisTesToefl.itp:
        return 'TOEFL ITP';
      case JenisTesToefl.ibt:
        return 'TOEFL iBT';
      case JenisTesToefl.prediction:
        return 'TOEFL Prediction';
    }
  }

  static JenisTesToefl? fromKey(String? key) {
    if (key == null || key.isEmpty) return null;
    for (final j in JenisTesToefl.values) {
      if (j.name == key) return j;
    }
    return null;
  }
}

class ToeflDataModel {
  final int skor;
  final JenisTesToefl? jenisTes; // opsional
  final DateTime? tanggalTes; // opsional

  const ToeflDataModel({
    required this.skor,
    this.jenisTes,
    this.tanggalTes,
  });

  factory ToeflDataModel.fromMap(Map<String, dynamic> data) {
    final tglRaw = data['tanggalTes'];
    return ToeflDataModel(
      skor: (data['skor'] as num?)?.toInt() ?? 0,
      jenisTes: JenisTesToefl.fromKey(data['jenisTes'] as String?),
      tanggalTes: tglRaw is Timestamp ? tglRaw.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'skor': skor,
      'jenisTes': jenisTes?.name,
      'tanggalTes': tanggalTes != null ? Timestamp.fromDate(tanggalTes!) : null,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }
}