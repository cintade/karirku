import 'package:cloud_firestore/cloud_firestore.dart';

// Model untuk Paired Comparison Option
class PilihanPasangan {
  final String isiPernyataan;
  final String tipeRiasec;

  const PilihanPasangan({
    required this.isiPernyataan,
    required this.tipeRiasec,
  });

  factory PilihanPasangan.fromMap(Map<String, dynamic> map) {
    return PilihanPasangan(
      isiPernyataan: map['isi_pernyataan'] ?? '',
      tipeRiasec: map['tipe_riasec'] ?? '',
    );
  }
}

// Model utama Soal RIASEC - sesuai ERD
class SoalRiasecModel {
  final String id; // Document ID Firestore
  final String soalId; // soal_id field
  final String tipeMetode; // 'paired_comparison' atau 'likert'
  final String tipeRiasec; // 'R','I','A','S','E','C' - untuk likert
  final String isiPernyataan; // isi_pernyataan - untuk likert
  final int bobot;
  final int urutan;

  // Hanya untuk paired comparison
  final PilihanPasangan? pilihanA;
  final PilihanPasangan? pilihanB;
  final String? dimensiDiukur; // contoh: "R vs I"

  const SoalRiasecModel({
    required this.id,
    required this.soalId,
    required this.tipeMetode,
    this.tipeRiasec = '',
    this.isiPernyataan = '',
    this.bobot = 1,
    this.urutan = 0,
    this.pilihanA,
    this.pilihanB,
    this.dimensiDiukur,
  });

  bool get isPairedComparison => tipeMetode == 'paired';
  bool get isLikert => tipeMetode == 'likert';

  factory SoalRiasecModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return SoalRiasecModel(
      id: doc.id,
      soalId: doc.id,
      tipeMetode: data['metode'] ?? '',
      tipeRiasec: data['tipe'] ?? '',
      isiPernyataan: data['pernyataan'] ?? '',
      bobot: data['bobot'] ?? 1,
      urutan: data['no'] ?? 0,
      pilihanA: data['pernyataanA'] != null
          ? PilihanPasangan(
              isiPernyataan: data['pernyataanA'] ?? '',
              tipeRiasec: data['tipeA'] ?? '',
            )
          : null,
      pilihanB: data['pernyataanB'] != null
          ? PilihanPasangan(
              isiPernyataan: data['pernyataanB'] ?? '',
              tipeRiasec: data['tipeB'] ?? '',
            )
          : null,
      dimensiDiukur: data['tipeA'] != null && data['tipeB'] != null
          ? '${data['tipeA']} vs ${data['tipeB']}'
          : null,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'soal_id': soalId,
      'tipe_metode': tipeMetode,
      'tipe_riasec': tipeRiasec,
      'isi_pernyataan': isiPernyataan,
      'bobot': bobot,
      'urutan': urutan,
    };
  }
}
