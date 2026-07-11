import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Enum Dimensi & Format ────────────────────────────────────────────────────
enum Dimensi {
  analitis('analitis', 'Analitis', 'A'),
  kreatif('kreatif', 'Kreatif', 'K'),
  praktis('praktis', 'Praktis', 'P');

  final String kode;
  final String label;
  final String huruf; // untuk membentuk docId, contoh "P"
  const Dimensi(this.kode, this.label, this.huruf);

  static Dimensi fromString(String? val) {
    return Dimensi.values.firstWhere(
      (e) => e.kode == val?.toLowerCase(),
      orElse: () => Dimensi.analitis,
    );
  }
}

enum FormatSoal {
  figural('figural', 'Figural', 'F'),
  kuantitatif('kuantitatif', 'Kuantitatif', 'K'),
  verbal('verbal', 'Verbal', 'V');

  final String kode;
  final String label;
  final String huruf;
  const FormatSoal(this.kode, this.label, this.huruf);

  static FormatSoal fromString(String? val) {
    return FormatSoal.values.firstWhere(
      (e) => e.kode == val?.toLowerCase(),
      orElse: () => FormatSoal.verbal,
    );
  }
}

// ─── Model Bakat (collection: bakat) ──────────────────────────────────────────
// Document ID format: "{Dimensi}-{Format}", contoh "Praktis-Figural"
// Fields: bakat_id (kode singkat, contoh "P-F"), nama_bakat, deskripsi
class BakatModel {
  final String bakatId;
  final String namaBakat;
  final String deskripsi;

  const BakatModel({
    required this.bakatId,
    required this.namaBakat,
    required this.deskripsi,
  });

  factory BakatModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return BakatModel(
      bakatId: d['bakat_id'] ?? doc.id,
      namaBakat: d['nama_bakat'] ?? '',
      deskripsi: d['deskripsi'] ?? '',
    );
  }

  factory BakatModel.fallback(String docId, String nama) {
    return BakatModel(
      bakatId: docId,
      namaBakat: nama,
      deskripsi: 'Deskripsi untuk kombinasi $nama belum tersedia. '
          'Hubungi admin untuk melengkapi data ini.',
    );
  }
}

// ─── Repository ───────────────────────────────────────────────────────────────
class BakatRepository {
  final FirebaseFirestore _firestore;
  static const _col = 'bakat';

  BakatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Ambil deskripsi berdasarkan kombinasi dimensi + format dominan
  /// Document ID dibentuk: "{DimensiLabel}-{FormatLabel}", contoh "Praktis-Figural"
  Future<BakatModel> getBakat(Dimensi dimensi, FormatSoal format) async {
    final docId = '${dimensi.label}-${format.label}';
    try {
      final doc = await _firestore.collection(_col).doc(docId).get();
      if (doc.exists) return BakatModel.fromFirestore(doc);
      return BakatModel.fallback(docId, docId);
    } catch (e) {
      return BakatModel.fallback(docId, docId);
    }
  }
}
