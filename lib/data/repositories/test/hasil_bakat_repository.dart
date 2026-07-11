import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/test/bakat_model.dart';

// ─── Model Hasil Bakat (collection: hasil_bakat) ─────────────────────────────
// Fields sesuai ERD: hasil_id, mahasiswa_id, skor_persubtes, skor_perkategori,
//                     total_skor, kategori_hasil, deskripsi, tanggal_tes
//
// skor_persubtes  : skor per 9 kombinasi, contoh {'Analitis-Figural': 80, ...}
// skor_perkategori: skor per 3 dimensi (rata2 dari 3 subtes-nya), contoh {'analitis': 75, ...}
// kategori_hasil  : kombinasi dominan, contoh "Praktis-Figural"
class HasilBakatModel {
  final String? hasilId;
  final String mahasiswaId;

  final Map<String, int> skorPersubtes; // 9 kombinasi
  final Map<String, int> skorPerkategori; // 3 dimensi (rata-rata)
  final int totalSkor;
  final String kategoriHasil; // contoh "Praktis-Figural"
  final String deskripsi;

  final DateTime? tanggalTes;

  const HasilBakatModel({
    this.hasilId,
    required this.mahasiswaId,
    required this.skorPersubtes,
    required this.skorPerkategori,
    required this.totalSkor,
    required this.kategoriHasil,
    required this.deskripsi,
    this.tanggalTes,
  });

  factory HasilBakatModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return HasilBakatModel(
      hasilId: doc.id,
      mahasiswaId: d['mahasiswa_id'] ?? '',
      skorPersubtes: Map<String, int>.from(d['skor_persubtes'] ?? {}),
      skorPerkategori: Map<String, int>.from(d['skor_perkategori'] ?? {}),
      totalSkor: (d['total_skor'] as num?)?.toInt() ?? 0,
      kategoriHasil: d['kategori_hasil'] ?? '',
      deskripsi: d['deskripsi'] ?? '',
      tanggalTes: (d['tanggal_tes'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mahasiswa_id': mahasiswaId,
      'skor_persubtes': skorPersubtes,
      'skor_perkategori': skorPerkategori,
      'total_skor': totalSkor,
      'kategori_hasil': kategoriHasil,
      'deskripsi': deskripsi,
      'tanggal_tes': tanggalTes != null
          ? Timestamp.fromDate(tanggalTes!)
          : FieldValue.serverTimestamp(),
    };
  }
}

// ─── Repository ───────────────────────────────────────────────────────────────
class HasilBakatRepository {
  final FirebaseFirestore _firestore;
  static const _col = 'hasil_bakat';

  HasilBakatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Simpan hasil akhir tes Sternberg (9 subtes) ke Firestore
  ///
  /// [skorPersubtes100] : skor skala 0-100 per kombinasi "Dimensi-Format",
  ///   contoh {'Analitis-Figural': 80, 'Analitis-Kuantitatif': 60, ...} (9 entries)
  Future<HasilBakatModel> simpanHasil({
    required String mahasiswaId,
    required Map<String, int> skorPersubtes100,
  }) async {
    try {
      // 1. Tentukan kombinasi dominan (skor tertinggi dari 9 subtes)
      final sortedSubtes = skorPersubtes100.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final kombinasiDominan =
          sortedSubtes.first.key; // contoh "Praktis-Figural"

      // 2. Hitung skor rata-rata per dimensi (3 kategori besar)
      final skorPerkategori = _hitungSkorPerDimensi(skorPersubtes100);

      // 3. Parse kombinasi dominan jadi Dimensi + Format, ambil deskripsi dari `bakat`
      final parts = kombinasiDominan.split('-');
      final dimensiDominan = Dimensi.values.firstWhere(
        (d) => d.label == parts[0],
        orElse: () => Dimensi.analitis,
      );
      final formatDominan = FormatSoal.values.firstWhere(
        (f) => f.label == (parts.length > 1 ? parts[1] : ''),
        orElse: () => FormatSoal.verbal,
      );

      final bakatRepo = BakatRepository();
      final bakat = await bakatRepo.getBakat(dimensiDominan, formatDominan);

      // 4. Total skor keseluruhan
      final totalSkor = skorPersubtes100.values.fold(0, (sum, v) => sum + v);

      // 5. Buat & simpan model hasil
      final now = DateTime.now();
      final hasil = HasilBakatModel(
        mahasiswaId: mahasiswaId,
        skorPersubtes: skorPersubtes100,
        skorPerkategori: skorPerkategori,
        totalSkor: totalSkor,
        kategoriHasil: kombinasiDominan,
        deskripsi: bakat.deskripsi,
        tanggalTes: now,
      );

      await _firestore
          .collection(_col)
          .doc(mahasiswaId)
          .set(hasil.toFirestore());

      // 6. Update status "selesai" di users/{uid}/test_results/sternberg
      await _firestore
          .collection('users')
          .doc(mahasiswaId)
          .collection('test_results')
          .doc('sternberg')
          .set({
        'isDone': true,
        'completedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return hasil;
    } catch (e) {
      throw Exception('Gagal menyimpan hasil bakat: $e');
    }
  }

  /// Hitung rata-rata skor per dimensi dari 9 subtes
  /// Contoh: Analitis = rata-rata(Analitis-Figural, Analitis-Kuantitatif, Analitis-Verbal)
  Map<String, int> _hitungSkorPerDimensi(Map<String, int> skorPersubtes) {
    final result = <String, int>{};
    for (final dim in Dimensi.values) {
      final subtesDimensiIni = skorPersubtes.entries
          .where((e) => e.key.startsWith(dim.label))
          .map((e) => e.value)
          .toList();
      final rata = subtesDimensiIni.isEmpty
          ? 0
          : (subtesDimensiIni.reduce((a, b) => a + b) / subtesDimensiIni.length)
              .round();
      result[dim.kode] = rata;
    }
    return result;
  }

  /// Ambil hasil bakat milik mahasiswa (kalau sudah pernah tes)
  Future<HasilBakatModel?> getHasil(String mahasiswaId) async {
    try {
      final doc = await _firestore.collection(_col).doc(mahasiswaId).get();
      if (!doc.exists) return null;
      return HasilBakatModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }
}
