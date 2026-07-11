import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/test/disc_deskripsi_model.dart';

// ─── Model Hasil DISC (collection: hasil_disc) ───────────────────────────────
// Fields sesuai ERD: hasil_id, mahasiswa_id, skor_D/I/S/C, tipe_dominan,
//                     deskripsi, tanggal_tes
class HasilDiscModel {
  final String? hasilId;
  final String mahasiswaId;

  final int skorD;
  final int skorI;
  final int skorS;
  final int skorC;

  final String tipeDominan; // "D"/"I"/"S"/"C"
  final String deskripsi;

  final DateTime? tanggalTes;

  const HasilDiscModel({
    this.hasilId,
    required this.mahasiswaId,
    required this.skorD,
    required this.skorI,
    required this.skorS,
    required this.skorC,
    required this.tipeDominan,
    required this.deskripsi,
    this.tanggalTes,
  });

  Map<String, int> get skorMap =>
      {'D': skorD, 'I': skorI, 'S': skorS, 'C': skorC};

  factory HasilDiscModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return HasilDiscModel(
      hasilId: doc.id,
      mahasiswaId: d['mahasiswa_id'] ?? '',
      skorD: (d['skor_D'] as num?)?.toInt() ?? 0,
      skorI: (d['skor_I'] as num?)?.toInt() ?? 0,
      skorS: (d['skor_S'] as num?)?.toInt() ?? 0,
      skorC: (d['skor_C'] as num?)?.toInt() ?? 0,
      tipeDominan: d['tipe_dominan'] ?? '',
      deskripsi: d['deskripsi'] ?? '',
      tanggalTes: (d['tanggal_tes'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mahasiswa_id': mahasiswaId,
      'skor_D': skorD,
      'skor_I': skorI,
      'skor_S': skorS,
      'skor_C': skorC,
      'tipe_dominan': tipeDominan,
      'deskripsi': deskripsi,
      'tanggal_tes': tanggalTes != null
          ? Timestamp.fromDate(tanggalTes!)
          : FieldValue.serverTimestamp(),
    };
  }
}

// ─── Repository ───────────────────────────────────────────────────────────────
class HasilDiscRepository {
  final FirebaseFirestore _firestore;
  static const _col = 'hasil_disc';

  HasilDiscRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const Map<String, String> _label = {
    'D': 'Dominance',
    'I': 'Influence',
    'S': 'Steadiness',
    'C': 'Conscientiousness',
  };

  /// Simpan hasil akhir DISC ke Firestore (sesuai ERD)
  ///
  /// [skorDisc] : skor mentah per dimensi, contoh {'D': 8, 'I': 5, 'S': 3, 'C': 8}
  Future<HasilDiscModel> simpanHasil({
    required String mahasiswaId,
    required Map<String, int> skorDisc,
  }) async {
    try {
      // 1. Tentukan dimensi dominan (skor tertinggi)
      final sorted = skorDisc.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final dominan = sorted.first.key;

      // 2. Ambil deskripsi dari collection `DISC`
      final discRepo = DiscDeskripsiRepository();
      final deskripsiModel = await discRepo.getDeskripsi(
        dominan,
        _label[dominan] ?? dominan,
      );

      // 3. Buat & simpan model hasil
      final now = DateTime.now();
      final hasil = HasilDiscModel(
        mahasiswaId: mahasiswaId,
        skorD: skorDisc['D'] ?? 0,
        skorI: skorDisc['I'] ?? 0,
        skorS: skorDisc['S'] ?? 0,
        skorC: skorDisc['C'] ?? 0,
        tipeDominan: dominan,
        deskripsi: deskripsiModel.deskripsi,
        tanggalTes: now,
      );

      await _firestore
          .collection(_col)
          .doc(mahasiswaId)
          .set(hasil.toFirestore());

      // 4. Update status "selesai" di users/{uid}/test_results/disc
      await _firestore
          .collection('users')
          .doc(mahasiswaId)
          .collection('test_results')
          .doc('disc')
          .set({
        'isDone': true,
        'completedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return hasil;
    } catch (e) {
      throw Exception('Gagal menyimpan hasil DISC: $e');
    }
  }

  /// Ambil hasil DISC milik mahasiswa (kalau sudah pernah tes)
  Future<HasilDiscModel?> getHasil(String mahasiswaId) async {
    try {
      final doc = await _firestore.collection(_col).doc(mahasiswaId).get();
      if (!doc.exists) return null;
      return HasilDiscModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }
}
