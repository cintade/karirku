import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/test/sternberg_model.dart.dart';
import 'package:karirku/data/models/test/bakat_model.dart';
import 'package:karirku/data/repositories/test/hasil_bakat_repository.dart';

class SternbergRepository {
  final FirebaseFirestore _firestore;

  static const _colSoal = 'soal_sternberg';
  static const _colJawaban = 'jawaban_sternberg';

  SternbergRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ─── Ambil semua soal dari Firebase ────────────────────────────────────────
  Future<List<SoalSternbergModel>> getSoal() async {
    try {
      final snap = await _firestore.collection(_colSoal).get();

      if (snap.docs.isEmpty) {
        throw Exception('Soal Sternberg belum tersedia');
      }

      final list =
          snap.docs.map((d) => SoalSternbergModel.fromFirestore(d)).toList();

      list.sort((a, b) {
        final partCompare = a.noPart.compareTo(b.noPart);
        if (partCompare != 0) return partCompare;
        return a.noSoal.compareTo(b.noSoal);
      });

      return list;
    } catch (e) {
      throw Exception('Gagal memuat soal: $e');
    }
  }

  // ─── Submit jawaban ke Firebase (batch write) ───────────────────────────────
  // Menghitung skor untuk 9 kombinasi Dimensi-Format, contoh:
  // "Analitis-Figural", "Analitis-Kuantitatif", "Analitis-Verbal",
  // "Kreatif-Figural", ... dst (3 dimensi x 3 format = 9 subtes)
  Future<HasilSternberg> submitJawaban({
    required String mahasiswaId,
    required List<SoalSternbergModel> soalList,
    required Map<String, String> jawaban, // docId -> huruf pilihan (A/B/C/D)
  }) async {
    try {
      final batch = _firestore.batch();
      final now = DateTime.now();

      // Inisialisasi counter untuk 9 kombinasi
      final benarPerSubtes = <String, int>{};
      final totalPerSubtes = <String, int>{};
      for (final dim in Dimensi.values) {
        for (final fmt in FormatSoal.values) {
          final key = '${dim.label}-${fmt.label}';
          benarPerSubtes[key] = 0;
          totalPerSubtes[key] = 0;
        }
      }

      final skorPerSoal = <String, int>{};

      for (final soal in soalList) {
        final pilihanUser = jawaban[soal.docId] ?? '';
        final benar = pilihanUser == soal.jawabanBenar;
        final skor = benar ? soal.bobot : 0;
        skorPerSoal[soal.docId] = skor;

        final dim = Dimensi.fromString(soal.dimensi);
        final fmt = FormatSoal.fromString(soal.format);
        final key = '${dim.label}-${fmt.label}';

        totalPerSubtes[key] = (totalPerSubtes[key] ?? 0) + 1;
        if (benar) {
          benarPerSubtes[key] = (benarPerSubtes[key] ?? 0) + 1;
        }

        final docRef = _firestore.collection(_colJawaban).doc();
        batch.set(
            docRef,
            JawabanSternbergModel(
              mahasiswaId: mahasiswaId,
              soalId: soal.docId,
              noPart: soal.noPart,
              noSoal: soal.noSoal,
              dimensi: soal.dimensi,
              pilihan: pilihanUser,
              benarSalah: benar,
              skor: skor,
              tanggalPengerjaan: now,
            ).toFirestore());
      }

      await batch.commit();

      // Konversi ke skala 0-100 per subtes (persentase jawaban benar)
      final skorPersubtes100 = <String, int>{};
      for (final key in benarPerSubtes.keys) {
        final total = totalPerSubtes[key] ?? 0;
        skorPersubtes100[key] =
            total > 0 ? ((benarPerSubtes[key]! / total) * 100).round() : 0;
      }

      // Simpan ke hasil_bakat sesuai ERD (otomatis hitung dimensi dominan + ambil deskripsi)
      final hasilBakatRepo = HasilBakatRepository();
      final hasilBakat = await hasilBakatRepo.simpanHasil(
        mahasiswaId: mahasiswaId,
        skorPersubtes100: skorPersubtes100,
      );

      // Tentukan dimensi dominan (dari skor_perkategori hasil_bakat)
      final skorKategori = hasilBakat.skorPerkategori;
      final dominanKode =
          skorKategori.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
      final dominan = Dimensi.fromString(dominanKode);

      return HasilSternberg(
        skorAnalitis: skorKategori['analitis'] ?? 0,
        skorKreatif: skorKategori['kreatif'] ?? 0,
        skorPraktis: skorKategori['praktis'] ?? 0,
        totalAnalitis: soalList.where((s) => s.dimensi == 'analitis').length,
        totalKreatif: soalList.where((s) => s.dimensi == 'kreatif').length,
        totalPraktis: soalList.where((s) => s.dimensi == 'praktis').length,
        dominan: _toDimensiSternberg(dominan),
      );
    } catch (e) {
      throw Exception('Gagal menyimpan jawaban: $e');
    }
  }

  DimensiSternberg _toDimensiSternberg(Dimensi d) {
    switch (d) {
      case Dimensi.analitis:
        return DimensiSternberg.analitis;
      case Dimensi.kreatif:
        return DimensiSternberg.kreatif;
      case Dimensi.praktis:
        return DimensiSternberg.praktis;
    }
  }

  // ─── Cek apakah sudah pernah mengerjakan ───────────────────────────────────
  Future<bool> sudahMengerjakan(String mahasiswaId) async {
    try {
      final snap = await _firestore
          .collection(_colJawaban)
          .where('mahasiswa_id', isEqualTo: mahasiswaId)
          .limit(1)
          .get();
      return snap.docs.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
