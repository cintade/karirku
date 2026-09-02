import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/test/hasil_riasec_model.dart';
import 'package:karirku/data/models/test/minat_model.dart';
import 'package:karirku/core/utils/riasec_calculator.dart';

class HasilRiasecRepository {
  final FirebaseFirestore _firestore;
  static const _col = 'hasil_riasec';

  HasilRiasecRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const Map<String, String> _label = {
    'R': 'Realistic',
    'I': 'Investigative',
    'A': 'Artistic',
    'S': 'Social',
    'E': 'Enterprising',
    'C': 'Conventional',
  };

  /// Simpan hasil akhir RIASEC ke Firestore.
  ///
  /// [skorPc]      : skor Paired Comparison mentah per dimensi
  ///                 (jumlahMenang_d × 5), contoh {'R': 20, 'I': 10, ...}
  /// [skorLikert]  : total skor Likert (1-5) per dimensi, DIJUMLAHKAN
  ///                 (tidak dirata-rata), contoh {'R': 23, 'I': 17, ...}
  ///
  /// Skor gabungan dihitung lewat RiasecCalculator.hitungSkorGabungan
  /// dengan rumus:
  ///   skorAkhir_d = (skorPaired_d + totalLikert_d) / 2
  /// -- sama seperti yang dipakai di RiasecBloc, supaya field yang
  /// tersimpan di Firestore konsisten dengan yang dilihat user, bukan
  /// dua hasil yang berbeda.
  Future<HasilRiasecModel> simpanHasil({
    required String mahasiswaId,
    required Map<String, int> skorPc,
    required Map<String, int> skorLikert,
  }) async {
    try {
      // 1. Hitung skor gabungan per dimensi: (skorPaired + totalLikert) / 2
      final skorGabunganDouble = RiasecCalculator.hitungSkorGabungan(
        skorPaired: skorPc,
        totalLikert: skorLikert,
      );
      final skorGabungan =
          skorGabunganDouble.map((k, v) => MapEntry(k, v.round()));

      // 2. Urutkan untuk cari 2 tertinggi → tipe dominan
      final sorted = skorGabungan.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final dominan1 = sorted[0].key;
      final dominan2 = sorted[1].key;
      final tipeDominan = dominan1 + dominan2;

      // 3. Ambil deskripsi gabungan dari collection `minat`
      final minatRepo = MinatRepository();
      final minatList = await minatRepo.getMinatGabungan(
        dominan1,
        dominan2,
        _label[dominan1]!,
        _label[dominan2]!,
      );
      final deskripsiGabungan = minatList
          .map((m) => '${m.minatId} — ${m.namaMinat}: ${m.deskripsi}')
          .join('\n\n');

      // 4. Buat model hasil
      final now = DateTime.now();
      final hasil = HasilRiasecModel(
        mahasiswaId: mahasiswaId,
        skorR: skorGabungan['R'] ?? 0,
        skorI: skorGabungan['I'] ?? 0,
        skorA: skorGabungan['A'] ?? 0,
        skorS: skorGabungan['S'] ?? 0,
        skorE: skorGabungan['E'] ?? 0,
        skorC: skorGabungan['C'] ?? 0,
        tipeDominan: tipeDominan,
        deskripsi: deskripsiGabungan,
        skorPc: skorPc,
        skorLikert: skorLikert,
        skorGabungan: skorGabungan,
        tanggalTes: now,
      );

      // 5. Simpan ke Firestore (1 dokumen per mahasiswa, overwrite kalau sudah ada)
      final docRef = _firestore.collection(_col).doc(mahasiswaId);
      await docRef.set(hasil.toFirestore());

      // 6. Update status "selesai" di users/{uid}/test_results/riasec
      //    agar test_list_screen.dart bisa mendeteksi tes ini sudah dikerjakan
      await _firestore
          .collection('users')
          .doc(mahasiswaId)
          .collection('test_results')
          .doc('riasec')
          .set({
        'isDone': true,
        'completedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return hasil;
    } catch (e) {
      throw Exception('Gagal menyimpan hasil RIASEC: $e');
    }
  }

  /// Ambil hasil RIASEC milik mahasiswa (kalau sudah pernah tes)
  Future<HasilRiasecModel?> getHasil(String mahasiswaId) async {
    try {
      final doc = await _firestore.collection(_col).doc(mahasiswaId).get();
      if (!doc.exists) return null;
      return HasilRiasecModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }

  /// Cek apakah mahasiswa sudah pernah tes RIASEC
  Future<bool> sudahTes(String mahasiswaId) async {
    final hasil = await getHasil(mahasiswaId);
    return hasil != null;
  }
}
