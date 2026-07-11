import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Model Minat (collection: minat) ─────────────────────────────────────────
// Setiap dokumen = 1 huruf RIASEC (R, I, A, S, E, C)
// Fields sesuai data admin: minat_id, nama_minat, deskripsi
class MinatModel {
  final String minatId; // "R", "I", "A", dst
  final String namaMinat; // "Realistic", "Investigative", dst
  final String deskripsi; // paragraf penjelasan

  const MinatModel({
    required this.minatId,
    required this.namaMinat,
    required this.deskripsi,
  });

  factory MinatModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return MinatModel(
      minatId: d['minat_id'] ?? doc.id,
      namaMinat: d['nama_minat'] ?? '',
      deskripsi: d['deskripsi'] ?? '',
    );
  }

  factory MinatModel.fallback(String kode, String nama) {
    return MinatModel(
      minatId: kode,
      namaMinat: nama,
      deskripsi: 'Deskripsi untuk tipe $nama belum tersedia. '
          'Hubungi admin untuk melengkapi data ini.',
    );
  }
}

// ─── Repository ───────────────────────────────────────────────────────────────
class MinatRepository {
  final FirebaseFirestore _firestore;
  static const _col = 'minat';

  MinatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Ambil 1 deskripsi berdasarkan kode huruf tunggal, contoh "R"
  Future<MinatModel> getMinatByKode(String kode, String labelFallback) async {
    try {
      final doc = await _firestore.collection(_col).doc(kode).get();
      if (doc.exists) return MinatModel.fromFirestore(doc);
      return MinatModel.fallback(kode, labelFallback);
    } catch (e) {
      return MinatModel.fallback(kode, labelFallback);
    }
  }

  /// Ambil 2 deskripsi sekaligus untuk tipe dominan (kode1 + kode2)
  /// Contoh: getMinatGabungan('I', 'C', 'Investigative', 'Conventional')
  Future<List<MinatModel>> getMinatGabungan(
      String kode1, String kode2, String label1, String label2) async {
    final results = await Future.wait([
      getMinatByKode(kode1, label1),
      getMinatByKode(kode2, label2),
    ]);
    return results;
  }
}
