import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Model DISC Deskripsi (collection: DISC) ─────────────────────────────────
// Fields sesuai ERD: DISC_id, nama_DISC, Deskripsi
// docId = kode dimensi tunggal: "D", "I", "S", "C"
class DiscDeskripsiModel {
  final String discId;
  final String namaDisc;
  final String deskripsi;

  const DiscDeskripsiModel({
    required this.discId,
    required this.namaDisc,
    required this.deskripsi,
  });

  factory DiscDeskripsiModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return DiscDeskripsiModel(
      discId: d['DISC_id'] ?? doc.id,
      namaDisc: d['nama_DISC'] ?? '',
      deskripsi: d['Deskripsi'] ?? d['deskripsi'] ?? '',
    );
  }

  factory DiscDeskripsiModel.fallback(String kode, String nama) {
    return DiscDeskripsiModel(
      discId: kode,
      namaDisc: nama,
      deskripsi: 'Deskripsi untuk tipe $nama belum tersedia. '
          'Hubungi admin untuk melengkapi data ini.',
    );
  }
}

// ─── Repository ───────────────────────────────────────────────────────────────
class DiscDeskripsiRepository {
  final FirebaseFirestore _firestore;
  static const _col = 'DISC';

  DiscDeskripsiRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<DiscDeskripsiModel> getDeskripsi(
      String kode, String labelFallback) async {
    try {
      final doc = await _firestore.collection(_col).doc(kode).get();
      if (doc.exists) return DiscDeskripsiModel.fromFirestore(doc);
      return DiscDeskripsiModel.fallback(kode, labelFallback);
    } catch (e) {
      return DiscDeskripsiModel.fallback(kode, labelFallback);
    }
  }
}
