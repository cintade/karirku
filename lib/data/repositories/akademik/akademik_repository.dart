import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/akademik/mata_kuliah_model.dart';
import 'package:karirku/data/models/akademik/Sertifikasi_model.dart';

class AkademikRepository {
  final FirebaseFirestore _firestore;

  static const String _colMataKuliah = 'mata_kuliah';
  static const String _colDataAkademik = 'data_akademik';
  static const String _subColDiambil = 'mata_kuliah_diambil';
  // BARU: subkoleksi sertifikasi, pola sama seperti _subColDiambil
  static const String _subColSertifikasi = 'sertifikasi_diambil';
  // BARU: koleksi relasi karir <-> skema sertifikasi (pola sama seperti makukar)
  static const String _colSertifikasiKar = 'sertifikasikar';

  AkademikRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ─────────────────────────────────────────────
  // KATALOG MATA KULIAH
  // ─────────────────────────────────────────────

  /// Ambil semua mata kuliah aktif dari Firestore.
  /// Filter dilakukan di client agar tidak butuh composite index.
  Future<List<MataKuliahModel>> getKatalogMataKuliah() async {
    try {
      // FIX: hapus .where() agar tidak butuh index; filter setelah load
      final snap = await _firestore
          .collection(_colMataKuliah)
          // cast eksplisit agar fromFirestore menerima tipe yang tepat
          .withConverter<Map<String, dynamic>>(
            fromFirestore: (s, _) => s.data()!,
            toFirestore: (d, _) => d,
          )
          .get();

      // FIX: fromFirestore(doc) — doc adalah QueryDocumentSnapshot yang
      //      sudah punya .id bawaan; tidak perlu pisah data + id lagi.
      // Karena withConverter mengubah tipe snapshot, kita ambil raw snapshot:
      final rawSnap = await _firestore.collection(_colMataKuliah).get();

      final list = rawSnap.docs
          .map((doc) => MataKuliahModel.fromFirestore(doc))
          .where((mk) =>
              mk.aktif) // filter di client — field aktif sudah ada di model
          .toList();

      list.sort((a, b) => a.nama.compareTo(b.nama));
      return list;
    } catch (e) {
      throw Exception('Gagal memuat daftar mata kuliah: $e');
    }
  }

  /// Cari mata kuliah berdasarkan keyword (nama atau kode), tanpa index.
  Future<List<MataKuliahModel>> searchMataKuliah(String keyword) async {
    try {
      // FIX: ambil semua dulu, filter di client untuk hindari index Firestore
      final snap = await _firestore.collection(_colMataKuliah).get();
      final lower = keyword.toLowerCase();

      return snap.docs
          .map((doc) => MataKuliahModel.fromFirestore(doc))
          .where((mk) =>
              mk.aktif &&
              (mk.nama.toLowerCase().contains(lower) ||
                  mk.kode.toLowerCase().contains(lower)))
          .toList();
    } catch (e) {
      throw Exception('Gagal mencari mata kuliah: $e');
    }
  }

  // ─────────────────────────────────────────────
  // DATA AKADEMIK MAHASISWA
  // ─────────────────────────────────────────────

  /// Ambil mata kuliah yang sudah diambil mahasiswa.
  Future<List<MataKuliahDiambilModel>> getMataKuliahDiambil(
    String mahasiswaId,
  ) async {
    try {
      final snap = await _firestore
          .collection(_colDataAkademik)
          .doc(mahasiswaId)
          .collection(_subColDiambil)
          .get();

      // FIX: fromFirestore(doc) — satu argumen, snapshot langsung
      final list = snap.docs
          .map((doc) => MataKuliahDiambilModel.fromFirestore(doc))
          .toList();

      list.sort((a, b) => a.namaMataKuliah.compareTo(b.namaMataKuliah));
      return list;
    } catch (e) {
      throw Exception('Gagal memuat data akademik: $e');
    }
  }

  /// Simpan daftar mata kuliah (batch write, atomik).
  Future<void> simpanDataAkademik({
    required String mahasiswaId,
    required List<MataKuliahDiambilModel> daftarMK,
  }) async {
    if (daftarMK.isEmpty) {
      throw Exception('Daftar mata kuliah tidak boleh kosong');
    }
    for (final mk in daftarMK) {
      if (mk.nilaiHuruf.isEmpty) {
        throw Exception('Nilai untuk "${mk.namaMataKuliah}" belum diisi');
      }
    }
    final ids = daftarMK.map((mk) => mk.mataKuliahId).toList();
    final uniqueIds = ids.toSet();
    if (ids.length != uniqueIds.length) {
      throw Exception('Terdapat mata kuliah duplikat. Hapus salah satunya.');
    }

    try {
      final batch = _firestore.batch();
      final parentRef =
          _firestore.collection(_colDataAkademik).doc(mahasiswaId);

      batch.set(
        parentRef,
        {
          'mahasiswa_id': mahasiswaId,
          'total_sks': daftarMK.fold(0, (sum, mk) => sum + mk.sks),
          'total_mk': daftarMK.length,
          'updated_at': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      for (final mk in daftarMK) {
        final docRef = mk.id != null
            ? parentRef.collection(_subColDiambil).doc(mk.id)
            : parentRef.collection(_subColDiambil).doc();
        batch.set(docRef, mk.toFirestore(), SetOptions(merge: true));
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Gagal menyimpan data akademik: $e');
    }
  }

  // ─────────────────────────────────────────────
  // SERTIFIKASI UJI KOMPETENSI (BARU — opsional, tidak wajib diisi)
  // ─────────────────────────────────────────────

  /// Ambil sertifikasi yang sudah diisi mahasiswa.
  /// Bisa mengembalikan list kosong — itu valid, bukan error.
  Future<List<SertifikasiDiambilModel>> getSertifikasiDiambil(
    String mahasiswaId,
  ) async {
    try {
      final snap = await _firestore
          .collection(_colDataAkademik)
          .doc(mahasiswaId)
          .collection(_subColSertifikasi)
          .get();

      return snap.docs
          .map((doc) => SertifikasiDiambilModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat data sertifikasi: $e');
    }
  }

  /// Simpan/update satu entri sertifikasi.
  /// Document id = skema.key → otomatis upsert, tidak mungkin duplikat
  /// per skema per mahasiswa.
  Future<void> simpanSertifikasi({
    required String mahasiswaId,
    required SertifikasiDiambilModel sertifikasi,
  }) async {
    try {
      await _firestore
          .collection(_colDataAkademik)
          .doc(mahasiswaId)
          .collection(_subColSertifikasi)
          .doc(sertifikasi.skema.key)
          .set(sertifikasi.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      throw Exception('Gagal menyimpan sertifikasi: $e');
    }
  }

  /// Hapus satu entri sertifikasi (mis. user salah pilih, mau reset ke kosong).
  Future<void> hapusSertifikasi({
    required String mahasiswaId,
    required SkemaSertifikasi skema,
  }) async {
    try {
      await _firestore
          .collection(_colDataAkademik)
          .doc(mahasiswaId)
          .collection(_subColSertifikasi)
          .doc(skema.key)
          .delete();
    } catch (e) {
      throw Exception('Gagal menghapus sertifikasi: $e');
    }
  }

  /// Ambil bobot skema sertifikasi yang relevan untuk satu karir,
  /// dari koleksi sertifikasikar (pola sama seperti makukar untuk MK).
  /// Karir yang tidak punya baris relasi -> map kosong -> sertifikasi
  /// tidak mempengaruhi skor karir tsb sama sekali.
  Future<Map<SkemaSertifikasi, double>> getBobotSertifikasiUntukKarir(
    String karirId,
  ) async {
    try {
      final snap = await _firestore
          .collection(_colSertifikasiKar)
          .where('karirId', isEqualTo: karirId)
          .get();

      final result = <SkemaSertifikasi, double>{};
      for (final doc in snap.docs) {
        final data = doc.data();
        final skema = SkemaSertifikasi.fromKey(data['skema'] as String? ?? '');
        final bobot = (data['sertPrioritas'] as num?)?.toDouble() ?? 0.0;
        result[skema] = bobot;
      }
      return result;
    } catch (e) {
      throw Exception('Gagal memuat bobot sertifikasi karir: $e');
    }
  }

  // ─────────────────────────────────────────────
  // TOEFL (BARU — opsional, data tunggal per mahasiswa, terpisah dari
  // 5 skema uji kompetensi karena bukan skema kompetensi teknis).
  // Disimpan sebagai field 'toefl' langsung di dokumen data_akademik/{uid},
  // bukan subkoleksi, karena hanya ada 1 nilai per mahasiswa (bukan
  // berulang seperti sertifikasi). TIDAK dipakai di hitungKesiapanSAW() —
  // murni data pelengkap/tampilan, sama seperti skema "Lainnya".
  // ─────────────────────────────────────────────

  /// Ambil data TOEFL mahasiswa. Null kalau belum pernah diisi — itu valid.
  Future<ToeflDataModel?> getToefl(String mahasiswaId) async {
    try {
      final doc =
          await _firestore.collection(_colDataAkademik).doc(mahasiswaId).get();
      final data = doc.data();
      final toeflMap = data?['toefl'] as Map<String, dynamic>?;
      if (toeflMap == null) return null;
      return ToeflDataModel.fromMap(toeflMap);
    } catch (e) {
      throw Exception('Gagal memuat data TOEFL: $e');
    }
  }

  /// Simpan/update data TOEFL.
  Future<void> simpanToefl({
    required String mahasiswaId,
    required ToeflDataModel toefl,
  }) async {
    try {
      await _firestore.collection(_colDataAkademik).doc(mahasiswaId).set(
        {'toefl': toefl.toMap()},
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Gagal menyimpan data TOEFL: $e');
    }
  }

  /// Hapus/reset data TOEFL.
  Future<void> hapusToefl(String mahasiswaId) async {
    try {
      await _firestore.collection(_colDataAkademik).doc(mahasiswaId).set(
        {'toefl': FieldValue.delete()},
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Gagal menghapus data TOEFL: $e');
    }
  }

  /// Update nilai satu mata kuliah.
  /// FIX: field name disesuaikan dengan toFirestore() di model
  ///      (camelCase, bukan snake_case) agar konsisten.
  Future<void> updateNilai({
    required String mahasiswaId,
    required String mkDiambilId,
    required NilaiHuruf
        nilai, // FIX: terima enum, hitung nilaiTengah & normalisasi di sini
  }) async {
    try {
      await _firestore
          .collection(_colDataAkademik)
          .doc(mahasiswaId)
          .collection(_subColDiambil)
          .doc(mkDiambilId)
          .update({
        // FIX: field name harus cocok dengan toFirestore() — pakai camelCase
        'nilaiHuruf': nilai.label,
        'nilaiTengah': nilai.nilaiTengah, // 0–100
        'nilaiNormalisasi': nilai.nilaiNormalisasi, // 0.0–1.0
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw Exception('Gagal memperbarui nilai: $e');
    }
  }

  /// Hapus satu mata kuliah dari daftar.
  Future<void> hapusMataKuliah({
    required String mahasiswaId,
    required String mkDiambilId,
  }) async {
    try {
      await _firestore
          .collection(_colDataAkademik)
          .doc(mahasiswaId)
          .collection(_subColDiambil)
          .doc(mkDiambilId)
          .delete();
    } catch (e) {
      throw Exception('Gagal menghapus mata kuliah: $e');
    }
  }

  /// Hitung IPK dari daftar MK yang sudah diambil.
  /// FIX: bobotTotal sekarang getter di model → tidak perlu field manual.
  double hitungIPK(List<MataKuliahDiambilModel> daftarMK) {
    if (daftarMK.isEmpty) return 0.0;
    final totalBobot = daftarMK.fold(0.0, (sum, mk) => sum + mk.bobotTotal);
    final totalSKS = daftarMK.fold(0, (sum, mk) => sum + mk.sks);
    if (totalSKS == 0) return 0.0;
    return double.parse((totalBobot / totalSKS).toStringAsFixed(2));
  }

  /// Hitung total % kesiapan akademik untuk SAW.
  /// Rumus: Σ(nilaiNormalisasi × bobot) / Σ(bobot) × 100
  ///
  /// BARU: daftarSertifikasi & bobotPerSertifikasi bersifat OPSIONAL.
  /// - Kalau mahasiswa tidak isi sertifikasi sama sekali → parameter
  ///   kosong/null → hasil hitung SAMA PERSIS seperti sebelum fitur ini ada.
  /// - Entri sertifikasi yang belum lulus ATAU skemanya tidak relevan ke
  ///   karir ini (tidak ada di bobotPerSertifikasi) di-SKIP total — tidak
  ///   ikut menambah totalTerbobot MAUPUN totalBobot. Ini penting: kalau
  ///   ikut menambah totalBobot dengan kontribusi 0, mahasiswa yang belum
  ///   ikut uji akan dirugikan (skornya turun) padahal fiturnya opsional.
  double hitungKesiapanSAW(
    List<MataKuliahDiambilModel> daftarMK, {
    Map<String, double>? bobotPerMK, // key = mataKuliahId
    List<SertifikasiDiambilModel>? daftarSertifikasi,
    Map<SkemaSertifikasi, double>?
        bobotPerSertifikasi, // dari sertifikasikar, khusus 1 karir
  }) {
    if (daftarMK.isEmpty) return 0.0;

    double totalTerbobot = 0;
    double totalBobot = 0;

    for (final mk in daftarMK) {
      final bobot = bobotPerMK?[mk.mataKuliahId] ?? 1.0;
      totalTerbobot += mk.nilaiNormalisasi * bobot;
      totalBobot += bobot;
    }

    for (final sert in daftarSertifikasi ?? const []) {
      if (!sert.sudahLulus) continue; // belum uji / tidak lulus -> skip
      final bobot = bobotPerSertifikasi?[sert.skema];
      if (bobot == null) continue; // skema tidak relevan ke karir ini -> skip
      totalTerbobot += sert.nilaiNormalisasi * bobot; // nilaiNormalisasi = 1.0
      totalBobot += bobot;
    }

    if (totalBobot == 0) return 0.0;
    return (totalTerbobot / totalBobot * 100).clamp(0, 100);
  }

  /// Cek apakah mahasiswa sudah mengisi data akademik.
  Future<bool> sudahIsiDataAkademik(String mahasiswaId) async {
    try {
      final snap = await _firestore
          .collection(_colDataAkademik)
          .doc(mahasiswaId)
          .collection(_subColDiambil)
          .limit(1)
          .get();
      return snap.docs.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
