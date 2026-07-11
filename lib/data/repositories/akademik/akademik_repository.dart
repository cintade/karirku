import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/akademik/mata_kuliah_model.dart';

class AkademikRepository {
  final FirebaseFirestore _firestore;

  static const String _colMataKuliah = 'mata_kuliah';
  static const String _colDataAkademik = 'data_akademik';
  static const String _subColDiambil = 'mata_kuliah_diambil';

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
  /// Rumus: Σ(nilaiNormalisasi × bobot_mk) / Σ(bobot_mk) × 100
  /// Catatan: bobot_mk diasumsikan sama (1.0 per MK) jika tidak ada
  /// tabel prioritas; bisa diisi dari mapping karir jika tersedia.
  double hitungKesiapanSAW(
    List<MataKuliahDiambilModel> daftarMK, {
    Map<String, double>? bobotPerMK, // key = mataKuliahId
  }) {
    if (daftarMK.isEmpty) return 0.0;

    double totalTerbobot = 0;
    double totalBobot = 0;

    for (final mk in daftarMK) {
      final bobot = bobotPerMK?[mk.mataKuliahId] ?? 1.0;
      totalTerbobot += mk.nilaiNormalisasi * bobot;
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
