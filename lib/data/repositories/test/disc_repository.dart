import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/test/disc_model.dart';


class DiscRepository {
  final FirebaseFirestore _firestore;

  static const _colSoal = 'soal_disc';
  static const _colJawaban = 'jawaban_disc';
  static const _colHasil = 'hasil_disc';
  static const _colDisc = 'disc'; // collection deskripsi tipe DISC

  DiscRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ─── Ambil semua soal DISC dari Firebase ───────────────────────────────────
  Future<List<SoalDiscModel>> getSoal() async {
    try {
      final snap = await _firestore.collection(_colSoal).get();

      if (snap.docs.isEmpty) {
        throw Exception('Soal DISC belum tersedia');
      }

      final list = snap.docs
          .map((d) => SoalDiscModel.fromFirestore(d))
          .toList();

      // Urutkan berdasarkan no soal di client
      list.sort((a, b) => a.no.compareTo(b.no));
      return list;
    } catch (e) {
      throw Exception('Gagal memuat soal DISC: $e');
    }
  }

  // ─── Submit jawaban ke Firebase ────────────────────────────────────────────
  // Sistem DISC Most & Least:
  // Most  → +1 untuk dimensi yang dipilih
  // Least → -1 untuk dimensi yang dipilih (atau tidak ditambah, tergantung sistem)
  // Di sini: Most = +1, Least = diabaikan (skor dari Most saja)
  Future<HasilDiscModel> submitJawaban({
    required String mahasiswaId,
    required List<SoalDiscModel> soalList,
    required Map<String, JawabanDiscSoal> jawaban, // docId -> JawabanDiscSoal
  }) async {
    try {
      final batch = _firestore.batch();
      final now = DateTime.now();

      int skorD = 0, skorI = 0, skorS = 0, skorC = 0;

      for (final soal in soalList) {
        final jwb = jawaban[soal.docId];
        if (jwb == null || !jwb.sudahLengkap) continue;

        final most = jwb.mostDimensi ?? '';
        final least = jwb.leastDimensi ?? '';

        // Hitung skor: Most +1, Least diabaikan untuk total
        switch (most) {
          case 'D': skorD++; break;
          case 'I': skorI++; break;
          case 'S': skorS++; break;
          case 'C': skorC++; break;
        }

        // Kontribusi skor per jawaban (untuk disimpan di jawaban_disc)
        final jSkorD = most == 'D' ? 1 : 0;
        final jSkorI = most == 'I' ? 1 : 0;
        final jSkorS = most == 'S' ? 1 : 0;
        final jSkorC = most == 'C' ? 1 : 0;

        final docRef = _firestore.collection(_colJawaban).doc();
        batch.set(docRef, JawabanDiscModel(
          mahasiswaId: mahasiswaId,
          soalId: soal.docId,
          pilihanMost: most,
          pilihanLeast: least,
          skorD: jSkorD,
          skorI: jSkorI,
          skorS: jSkorS,
          skorC: jSkorC,
          tanggalPengerjaan: now,
        ).toFirestore());
      }

      await batch.commit();

      // Tentukan tipe dominan
      final skorMap = {'D': skorD, 'I': skorI, 'S': skorS, 'C': skorC};
      final dominan = skorMap.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;

      // Ambil deskripsi dari collection `disc`
      String deskripsi = '';
      try {
        final discDoc = await _firestore.collection(_colDisc).doc(dominan).get();
        if (discDoc.exists) {
          deskripsi = (discDoc.data() as Map<String, dynamic>)['deskripsi'] ?? '';
        }
      } catch (_) {}

      // Simpan hasil ke hasil_disc (1 dokumen per mahasiswa)
      final hasil = HasilDiscModel(
        mahasiswaId: mahasiswaId,
        skorD: skorD,
        skorI: skorI,
        skorS: skorS,
        skorC: skorC,
        tipeDominan: dominan,
        deskripsi: deskripsi,
        tanggalTes: now,
      );

      await _firestore.collection(_colHasil).doc(mahasiswaId)
          .set(hasil.toFirestore());

      // Update status "selesai" di users/{uid}/test_results/disc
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
      throw Exception('Gagal menyimpan jawaban DISC: $e');
    }
  }

  // ─── Ambil hasil DISC mahasiswa ─────────────────────────────────────────────
  Future<HasilDiscModel?> getHasil(String mahasiswaId) async {
    try {
      final doc = await _firestore.collection(_colHasil).doc(mahasiswaId).get();
      if (!doc.exists) return null;
      return HasilDiscModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }

  // ─── Cek sudah mengerjakan ─────────────────────────────────────────────────
  Future<bool> sudahMengerjakan(String mahasiswaId) async {
    final hasil = await getHasil(mahasiswaId);
    return hasil != null;
  }
}