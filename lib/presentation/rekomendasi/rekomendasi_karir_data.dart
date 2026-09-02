import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════════════════════════════════════════
// MODELS
// ═══════════════════════════════════════════════════════════════════════════

class HasilRiasec {
  final String tipeDominan;
  final List<String> tipeDominanList;
  final Map<String, double> skorNormal;

  HasilRiasec({
    required this.tipeDominan,
    required this.tipeDominanList,
    required this.skorNormal,
  });

  factory HasilRiasec.fromFirestore(Map<String, dynamic> data) {
    final skorRaw = <String, double>{
      'R': (data['skor_R'] as num? ?? 0).toDouble(),
      'I': (data['skor_I'] as num? ?? 0).toDouble(),
      'A': (data['skor_A'] as num? ?? 0).toDouble(),
      'S': (data['skor_S'] as num? ?? 0).toDouble(),
      'E': (data['skor_E'] as num? ?? 0).toDouble(),
      'C': (data['skor_C'] as num? ?? 0).toDouble(),
    };

    final totalSkor = skorRaw.values.fold(0.0, (s, v) => s + v);
    final skorNormal = skorRaw.map((k, v) => MapEntry(
        k, totalSkor > 0 ? (v / totalSkor) * 5.0 : 0.0)); //dinormalisasikan

    final dominan = (data['tipe_dominan'] as String? ?? '').toUpperCase();
    final dominanList = dominan.split('').where((c) => c != '/').toList();

    return HasilRiasec(
      tipeDominan: dominan,
      tipeDominanList: dominanList,
      skorNormal: skorNormal,
    );
  }
}

class HasilDisc {
  final String tipeDominan;
  final Map<String, double> skorNormal;

  HasilDisc({required this.tipeDominan, required this.skorNormal});

  factory HasilDisc.fromFirestore(Map<String, dynamic> data) {
    final skorRaw = <String, double>{
      'D': (data['skor_D'] as num? ?? 0).toDouble(),
      'I': (data['skor_I'] as num? ?? 0).toDouble(),
      'S': (data['skor_S'] as num? ?? 0).toDouble(),
      'C': (data['skor_C'] as num? ?? 0).toDouble(),
    };

    final totalSkor = skorRaw.values.fold(0.0, (s, v) => s + v);
    final skorNormal = skorRaw.map(
        (k, v) => MapEntry(k, totalSkor > 0 ? (v / totalSkor) * 5.0 : 0.0));

    return HasilDisc(
      tipeDominan: (data['tipe_dominan'] as String? ?? '').toUpperCase(),
      skorNormal: skorNormal,
    );
  }
}

class HasilSternberg {
  final String dominan;
  final Map<String, double> skorNormal;

  HasilSternberg({required this.dominan, required this.skorNormal});

  factory HasilSternberg.fromFirestore(Map<String, dynamic> data) {
    final skorPerkategori = Map<String, dynamic>.from(
      data['skor_perkategori'] as Map? ?? {},
    );

    String dominan = 'analitis';
    double skorMax = -1;
    skorPerkategori.forEach((key, value) {
      final skor = (value as num).toDouble();
      if (skor > skorMax) {
        skorMax = skor;
        dominan = key.toLowerCase();
      }
    });

    final totalSkor =
        skorPerkategori.values.fold(0.0, (s, v) => s + (v as num).toDouble());
    final skorNormal = skorPerkategori.map((k, v) => MapEntry(
          k.toLowerCase(),
          totalSkor > 0 ? ((v as num).toDouble() / totalSkor) * 5.0 : 0.0,
        ));

    return HasilSternberg(
      dominan: dominan,
      skorNormal: Map<String, double>.from(skorNormal),
    );
  }
}

/// Satu baris data akademik (mata kuliah yang SUDAH diambil mahasiswa +
/// nilai yang diperoleh). Sumber perhitungan SAW — BUKAN dari tes psikologi.
///
/// ⚠️ PENTING: `nilai` di sini SUDAH dalam skala 0–1 (hasil normalisasi dari
/// `nilaiNormalisasi` atau `nilai_bobot/4.0` — lihat fromMap di bawah).
/// Karena sudah 0–1, JANGAN dibagi lagi dengan skala maksimum apa pun di
/// engine (lihat catatan di hitungSaw pada rekomendasi_karir_engine.dart).
class DataAkademikItem {
  final String? docId;
  final String namaMk;
  final double nilai; // skala 0–1 (sudah ternormalisasi)
  final int? semester;

  const DataAkademikItem({
    this.docId,
    required this.namaMk,
    required this.nilai,
    this.semester,
  });

  factory DataAkademikItem.fromMap(Map<String, dynamic> d, {String? docId}) {
    // Utamakan skema camelCase (yang dipakai AkademikRepository saat ini)
    final namaMk =
        d['namaMataKuliah'] ?? d['nama_mata_kuliah'] ?? d['nama_mk'] ?? '';

    double nilai;
    if (d['nilaiNormalisasi'] != null) {
      nilai = (d['nilaiNormalisasi'] as num).toDouble(); // sudah skala 0–1
    } else if (d['nilai_bobot'] != null) {
      nilai =
          (d['nilai_bobot'] as num).toDouble() / 4.0; // skala lama 0–4 -> 0–1
    } else {
      nilai = 0;
    }

    final semesterRaw = d['semester'] ?? d['semester_diambil'];
    int? semester;
    if (semesterRaw is num) {
      semester = semesterRaw.toInt();
    } else if (semesterRaw is String) {
      semester = int.tryParse(semesterRaw);
    }

    return DataAkademikItem(
      docId: docId,
      namaMk: namaMk,
      nilai: nilai,
      semester: semester,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'nama_mk': namaMk,
        'nilai': nilai,
        if (semester != null) 'semester': semester,
        'updated_at': FieldValue.serverTimestamp(),
      };

  DataAkademikItem copyWith({
    String? namaMk,
    double? nilai,
    int? semester,
  }) =>
      DataAkademikItem(
        docId: docId,
        namaMk: namaMk ?? this.namaMk,
        nilai: nilai ?? this.nilai,
        semester: semester ?? this.semester,
      );
}

/// BARU: satu entri sertifikasi uji kompetensi yang sudah diisi mahasiswa
/// (opsional). Dipakai engine untuk menambah skor SAW kalau mahasiswa
/// lulus skema yang relevan dengan karir yang sedang dihitung.
class SertifikasiUserItem {
  final String
      skemaKey; // cocok dengan SkemaSertifikasi.key, mis. "webDeveloper"
  final bool sudahLulus;

  const SertifikasiUserItem({
    required this.skemaKey,
    required this.sudahLulus,
  });

  factory SertifikasiUserItem.fromMap(Map<String, dynamic> d,
      {required String skemaKey}) {
    return SertifikasiUserItem(
      skemaKey: skemaKey,
      sudahLulus: (d['status'] as String? ?? '') == 'lulus',
    );
  }
}

/// Opsi mata kuliah dari koleksi master (untuk dropdown).
class MataKuliahRingkas {
  final String mkId;
  final String mkNama;
  final int? mkSemester;

  const MataKuliahRingkas({
    required this.mkId,
    required this.mkNama,
    this.mkSemester,
  });
}

/// Satu dokumen aturan_rekomendasi.
class AturanRekomendasi {
  final String id;
  final String krId;
  final List<String> tipeRiasec;
  final List<String> tipeDisc;
  final List<String> kategoriBakat;
  final List<String> jenjangPendidikan;
  final int prioritas;

  const AturanRekomendasi({
    required this.id,
    required this.krId,
    required this.tipeRiasec,
    required this.tipeDisc,
    required this.kategoriBakat,
    required this.jenjangPendidikan,
    required this.prioritas,
  });

  factory AturanRekomendasi.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;

    List<String> asList(dynamic v) {
      if (v == null) return [];
      if (v is List) return List<String>.from(v.map((e) => e.toString()));
      final s = v.toString().trim();
      return s.isEmpty ? [] : [s];
    }

    return AturanRekomendasi(
      id: doc.id,
      krId: d['kr_id'] ?? '',
      tipeRiasec: asList(d['tipe_riasec']),
      tipeDisc: asList(d['tipe_disc']),
      kategoriBakat:
          asList(d['kategori_bakat']).map((e) => e.toLowerCase()).toList(),
      jenjangPendidikan: asList(d['jenjang_pendidikan']),
      prioritas: (d['prioritas_rekomendasi'] as num?)?.toInt() ?? 99,
    );
  }
}

/// Hasil akhir 1 kandidat karir — ditampilkan di screen "Hasil Tesmu Sudah Siap!".
class RekomendasiKarirItem {
  final String karirId;
  final String namaKarir;
  final String emoji;
  final double skorProfileMatching;
  final double persenKesiapanAkademik;
  final double skorAkhir;
  final String labelKecocokan;

  const RekomendasiKarirItem({
    required this.karirId,
    required this.namaKarir,
    required this.emoji,
    required this.skorProfileMatching,
    required this.persenKesiapanAkademik,
    required this.skorAkhir,
    required this.labelKecocokan,
  });
}

/// Konfigurasi bobot rekomendasi yang diatur admin lewat panel
/// Pengaturan > Konfigurasi Rekomendasi (Firestore:
/// `pengaturan_sistem/rekomendasi`). Ini class TOP-LEVEL — sejajar dengan
/// class model lain, BUKAN nested di dalam RekomendasiKarirRepository.
class PengaturanRekomendasi {
  final double bobotProfileMatching;
  final double bobotSaw;
  final double bobotCoreFactor;
  final double bobotSecondaryFactor;
  final double nilaiMaksimumAkademik;

  const PengaturanRekomendasi({
    this.bobotProfileMatching = 0.6,
    this.bobotSaw = 0.4,
    this.bobotCoreFactor = 0.6,
    this.bobotSecondaryFactor = 0.4,
    this.nilaiMaksimumAkademik = 4.0,
  });

  factory PengaturanRekomendasi.fromFirestore(Map<String, dynamic>? d) {
    if (d == null) return const PengaturanRekomendasi();
    return PengaturanRekomendasi(
      bobotProfileMatching:
          (d['bobot_profile_matching'] as num?)?.toDouble() ?? 0.6,
      bobotSaw: (d['bobot_saw'] as num?)?.toDouble() ?? 0.4,
      bobotCoreFactor: (d['bobot_core_factor'] as num?)?.toDouble() ?? 0.6,
      bobotSecondaryFactor:
          (d['bobot_secondary_factor'] as num?)?.toDouble() ?? 0.4,
      nilaiMaksimumAkademik:
          (d['nilai_maksimum_akademik'] as num?)?.toDouble() ?? 4.0,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// REPOSITORY — akses Firestore
// ═══════════════════════════════════════════════════════════════════════════
class RekomendasiKarirRepository {
  final _db = FirebaseFirestore.instance;

  // ── Hasil Tes ────────────────────────────────────────────────────────────

  Future<HasilRiasec?> getHasilRiasec(String uid) async {
    final doc = await _db.collection('hasil_riasec').doc(uid).get();
    if (!doc.exists) return null;
    return HasilRiasec.fromFirestore(doc.data()!);
  }

  Future<HasilDisc?> getHasilDisc(String uid) async {
    final doc = await _db.collection('hasil_disc').doc(uid).get();
    if (!doc.exists) return null;
    return HasilDisc.fromFirestore(doc.data()!);
  }

  // Collection hasil bakat = 'hasil_bakat' (bukan hasil_sternberg)
  Future<HasilSternberg?> getHasilSternberg(String uid) async {
    final doc = await _db.collection('hasil_bakat').doc(uid).get();
    if (!doc.exists) return null;
    return HasilSternberg.fromFirestore(doc.data()!);
  }

  // ── Data Akademik ────────────────────────────────────────────────────────

  Future<List<DataAkademikItem>> getDataAkademik(String uid) async {
    final snap = await _db
        .collection('data_akademik')
        .doc(uid)
        .collection('mata_kuliah_diambil')
        .get();
    return snap.docs
        .map((d) => DataAkademikItem.fromMap(d.data(), docId: d.id))
        .toList()
      ..sort((a, b) => (a.semester ?? 0).compareTo(b.semester ?? 0));
  }

  // BARU: sertifikasi uji kompetensi (opsional). List kosong = mahasiswa
  // belum isi apapun -> ini VALID, bukan error, dan sengaja tidak throw
  // supaya prosesRekomendasi() tidak gagal cuma gara-gara fitur opsional ini.
  Future<List<SertifikasiUserItem>> getSertifikasiUser(String uid) async {
    try {
      final snap = await _db
          .collection('data_akademik')
          .doc(uid)
          .collection('sertifikasi_diambil')
          .get();
      return snap.docs
          .map((d) => SertifikasiUserItem.fromMap(d.data(), skemaKey: d.id))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<MataKuliahRingkas>> getMataKuliahOptions() async {
    final snap = await _db.collection('mata_kuliah').get();
    final list = snap.docs.map((d) {
      final data = d.data();
      return MataKuliahRingkas(
        mkId: data['mk_id'] ?? d.id,
        mkNama: data['mk_nama'] ?? data['nama'] ?? '(tanpa nama)',
        mkSemester: (data['mk_semester'] as num?)?.toInt(),
      );
    }).toList();
    list.sort((a, b) => a.mkNama.compareTo(b.mkNama));
    return list;
  }

  Future<String> tambahNilaiMk(String uid, DataAkademikItem item) async {
    final ref = await _db
        .collection('data_akademik')
        .doc(uid)
        .collection('mata_kuliah_diambil')
        .add(item.toFirestore());
    return ref.id;
  }

  Future<void> updateNilaiMk(
      String uid, String docId, DataAkademikItem item) async {
    await _db
        .collection('data_akademik')
        .doc(uid)
        .collection('mata_kuliah_diambil')
        .doc(docId)
        .update(item.toFirestore());
  }

  Future<void> hapusNilaiMk(String uid, String docId) async {
    await _db
        .collection('data_akademik')
        .doc(uid)
        .collection('mata_kuliah_diambil')
        .doc(docId)
        .delete();
  }

  // ── Aturan & Karir ───────────────────────────────────────────────────────

  Future<List<AturanRekomendasi>> getSemuaAturan() async {
    final snap = await _db.collection('aturan_rekomendasi').get();
    return snap.docs.map((d) => AturanRekomendasi.fromFirestore(d)).toList();
  }

  Future<Map<String, dynamic>?> getKarir(String krId) async {
    final doc = await _db.collection('karir').doc(krId).get();
    return doc.exists ? doc.data() : null;
  }

  // ── Konfigurasi Rekomendasi (diatur admin) ──────────────────────────────

  /// Ambil konfigurasi bobot rekomendasi yang diatur admin lewat panel
  /// Pengaturan > Konfigurasi Rekomendasi. Fallback ke default 60:40
  /// kalau admin belum pernah menyimpan (dokumen belum ada).
  Future<PengaturanRekomendasi> getKonfigurasiRekomendasi() async {
    final doc =
        await _db.collection('pengaturan_sistem').doc('rekomendasi').get();
    return PengaturanRekomendasi.fromFirestore(doc.data());
  }

  // ── Simpan hasil tiap tahap (sesuai activity diagram) ────────────────────

  Future<void> simpanKandidatProfesi(String uid, List<String> karirIds) async {
    await _db.collection('kandidat_profesi').doc(uid).set({
      'karir_ids': karirIds,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> simpanRankingProfileMatching(
      String uid, List<Map<String, dynamic>> ranking) async {
    await _db.collection('ranking_profil_matching').doc(uid).set({
      'ranking': ranking,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> simpanHasilSaw(
      String uid, List<Map<String, dynamic>> hasilSaw) async {
    await _db.collection('hasil_saw').doc(uid).set({
      'hasil': hasilSaw,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> simpanRekomendasiFinal(
      String uid, List<RekomendasiKarirItem> hasil) async {
    await _db.collection('rekomendasi_karir').doc(uid).set({
      'rekomendasi': hasil
          .map((h) => {
                'karir_id': h.karirId,
                'nama_karir': h.namaKarir,
                'emoji': h.emoji,
                'skor_profile_matching': h.skorProfileMatching,
                'persen_kesiapan_akademik': h.persenKesiapanAkademik,
                'skor_akhir': h.skorAkhir,
                'label_kecocokan': h.labelKecocokan,
              })
          .toList(),
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  Future<List<RekomendasiKarirItem>?> getRekomendasiTersimpan(
      String uid) async {
    final doc = await _db.collection('rekomendasi_karir').doc(uid).get();
    if (!doc.exists) return null;
    final list =
        List<Map<String, dynamic>>.from(doc.data()?['rekomendasi'] ?? []);
    return list
        .map((m) => RekomendasiKarirItem(
              karirId: m['karir_id'] ?? '',
              namaKarir: m['nama_karir'] ?? '',
              emoji: m['emoji'] ?? '💼',
              skorProfileMatching:
                  (m['skor_profile_matching'] as num?)?.toDouble() ?? 0,
              persenKesiapanAkademik:
                  (m['persen_kesiapan_akademik'] as num?)?.toDouble() ?? 0,
              skorAkhir: (m['skor_akhir'] as num?)?.toDouble() ?? 0,
              labelKecocokan: m['label_kecocokan'] ?? '',
            ))
        .toList();
  }
}
