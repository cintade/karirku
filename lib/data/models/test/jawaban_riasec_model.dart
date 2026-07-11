import 'package:cloud_firestore/cloud_firestore.dart';

// Model sesuai ERD: jawaban_riasec
class JawabanRiasecModel {
  final String? id;              // Document ID
  final String jawabanId;        // jawaban_id
  final String soalId;           // soal_id (FK)
  final String mahasiswaId;      // mahasiswa_id (FK)
  final int pilihanSkor;         // pilihan_skor (1-5 untuk likert, atau index pilihan)
  final String? chosenRiasec;    // tipe RIASEC yang dipilih (untuk paired comparison)
  final String tipeMetode;       // 'paired_comparison' atau 'likert'
  final DateTime tanggalPengerjaan;

  const JawabanRiasecModel({
    this.id,
    required this.jawabanId,
    required this.soalId,
    required this.mahasiswaId,
    required this.pilihanSkor,
    this.chosenRiasec,
    required this.tipeMetode,
    required this.tanggalPengerjaan,
  });

  factory JawabanRiasecModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JawabanRiasecModel(
      id: doc.id,
      jawabanId: data['jawaban_id'] ?? '',
      soalId: data['soal_id'] ?? '',
      mahasiswaId: data['mahasiswa_id'] ?? '',
      pilihanSkor: data['pilihan_skor'] ?? 0,
      chosenRiasec: data['chosen_riasec'],
      tipeMetode: data['tipe_metode'] ?? '',
      tanggalPengerjaan: (data['tanggal_pengerjaan'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'jawaban_id': jawabanId,
      'soal_id': soalId,
      'mahasiswa_id': mahasiswaId,
      'pilihan_skor': pilihanSkor,
      'chosen_riasec': chosenRiasec,
      'tipe_metode': tipeMetode,
      'tanggal_pengerjaan': Timestamp.fromDate(tanggalPengerjaan),
    };
  }

  JawabanRiasecModel copyWith({
    String? id,
    String? jawabanId,
    String? soalId,
    String? mahasiswaId,
    int? pilihanSkor,
    String? chosenRiasec,
    String? tipeMetode,
    DateTime? tanggalPengerjaan,
  }) {
    return JawabanRiasecModel(
      id: id ?? this.id,
      jawabanId: jawabanId ?? this.jawabanId,
      soalId: soalId ?? this.soalId,
      mahasiswaId: mahasiswaId ?? this.mahasiswaId,
      pilihanSkor: pilihanSkor ?? this.pilihanSkor,
      chosenRiasec: chosenRiasec ?? this.chosenRiasec,
      tipeMetode: tipeMetode ?? this.tipeMetode,
      tanggalPengerjaan: tanggalPengerjaan ?? this.tanggalPengerjaan,
    );
  }
}
