import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/test/soal_riasec_model.dart';
import 'package:karirku/core/constants/firebase_constants.dart';
import 'package:karirku/data/models/test/jawaban_riasec_model.dart';

class RiasecRepository {
  final FirebaseFirestore _firestore;

  RiasecRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ============================================================
  // FETCH SOAL RIASEC dari Firebase
  // Soal sudah diinput via web admin, kita tinggal baca
  // ============================================================

  /// Ambil semua soal paired comparison, urut berdasarkan field 'urutan'
  Future<List<SoalRiasecModel>> getSoalPairedComparison() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseConstants.soalRiasecCollection)
          .where('metode', isEqualTo: 'paired')
          .orderBy('no')
          .get();

      // DEBUG
      for (final doc in snapshot.docs) {
        print('PAIRED FIRESTORE: ${doc.data()}');
      }

      final hasil = snapshot.docs
          .map((doc) => SoalRiasecModel.fromFirestore(doc))
          .toList();

      // DEBUG
      for (final soal in hasil) {
        print(
          'PAIRED MODEL -> '
          'A="${soal.pilihanA?.isiPernyataan}", '
          'B="${soal.pilihanB?.isiPernyataan}"',
        );
      }

      return hasil;
    } catch (e) {
      throw Exception('Gagal memuat soal paired comparison: $e');
    }
  }

  /// Ambil semua soal likert, urut berdasarkan field 'urutan'
  Future<List<SoalRiasecModel>> getSoalLikert() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseConstants.soalRiasecCollection)
          .where('metode', isEqualTo: 'likert')
          .orderBy('no')
          .get();

      // DEBUG
      for (final doc in snapshot.docs) {
        print('LIKERT FIRESTORE: ${doc.data()}');
      }

      final hasil = snapshot.docs
          .map((doc) => SoalRiasecModel.fromFirestore(doc))
          .toList();

      // DEBUG
      for (final soal in hasil) {
        print(
          'LIKERT MODEL -> '
          'isi="${soal.isiPernyataan}", '
          'tipe="${soal.tipeRiasec}"',
        );
      }

      return hasil;
    } catch (e) {
      throw Exception('Gagal memuat soal likert: $e');
    }
  }

  /// Ambil semua soal RIASEC sekaligus (paired + likert)
  Future<Map<String, List<SoalRiasecModel>>> getAllSoalRiasec() async {
    try {
      final results = await Future.wait([
        getSoalPairedComparison(),
        getSoalLikert(),
      ]);
      return {
        'paired': results[0],
        'likert': results[1],
      };
    } catch (e) {
      throw Exception('Gagal memuat soal RIASEC: $e');
    }
  }

  // ============================================================
  // SUBMIT JAWABAN ke Firebase
  // ============================================================

  /// Simpan semua jawaban RIASEC sekaligus (batch write = lebih efisien)
  Future<void> submitJawabanRiasec({
    required String mahasiswaId,
    required List<JawabanRiasecModel> jawaban,
  }) async {
    try {
      final batch = _firestore.batch();
      final now = DateTime.now();

      for (var j in jawaban) {
        final docRef = _firestore
            .collection(FirebaseConstants.jawabanRiasecCollection)
            .doc();

        batch.set(docRef, j.copyWith(tanggalPengerjaan: now).toFirestore());
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Gagal menyimpan jawaban: $e');
    }
  }

  /// Cek apakah mahasiswa sudah pernah mengerjakan RIASEC
  Future<bool> sudahMengerjakanRiasec(String mahasiswaId) async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseConstants.jawabanRiasecCollection)
          .where('mahasiswa_id', isEqualTo: mahasiswaId)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
