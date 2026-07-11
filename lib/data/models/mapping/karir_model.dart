import 'package:cloud_firestore/cloud_firestore.dart';

/// Model data Karir — sesuai struktur ASLI Firestore (collection "karir").
/// TIDAK ADA collection relasi terpisah. Hubungan Karir <-> Mata Kuliah
/// ada di field [mkPendukung] (array nama mata kuliah). Urutan array =
/// prioritas (index 0 = paling penting).
class Karir {
  final String karirId; // Firestore Document ID
  final String nama;
  final String deskripsi;
  final String emoji;
  final List<String> disc;
  final List<String> riasec;
  final String sternberg;
  final List<String> skillUtama;
  final int jumlahMahasiswa;
  final int rataRataKesiapan;
  final List<String> mkPendukung;

  Karir({
    required this.karirId,
    required this.nama,
    required this.deskripsi,
    required this.emoji,
    required this.disc,
    required this.riasec,
    required this.sternberg,
    required this.skillUtama,
    required this.jumlahMahasiswa,
    required this.rataRataKesiapan,
    required this.mkPendukung,
  });

  factory Karir.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Karir(
      karirId: doc.id,
      nama: data['nama'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      emoji: data['emoji'] ?? '💼',
      disc: List<String>.from(data['disc'] ?? const []),
      riasec: List<String>.from(data['riasec'] ?? const []),
      sternberg: data['sternberg'] ?? '',
      skillUtama: List<String>.from(data['skill_utama'] ?? const []),
      jumlahMahasiswa: (data['jumlah_mahasiswa'] as num?)?.toInt() ?? 0,
      rataRataKesiapan: (data['rata_rata_kesiapan'] as num?)?.toInt() ?? 0,
      mkPendukung: List<String>.from(data['mk_pendukung'] ?? const []),
    );
  }
}

/// Pita prioritas hasil pembagian otomatis array [Karir.mkPendukung]
/// menjadi 3 bagian: 1/3 awal = tinggi, 1/3 tengah = sedang, 1/3 akhir
/// = opsional. Dipakai konsisten di seluruh fitur mapping (mobile & admin).
class MkBandSplit {
  final List<String> tinggi;
  final List<String> sedang;
  final List<String> opsional;
  const MkBandSplit({required this.tinggi, required this.sedang, required this.opsional});
}

MkBandSplit splitMkPendukungBands(List<String> mkPendukung) {
  final total = mkPendukung.length;
  if (total == 0) {
    return const MkBandSplit(tinggi: [], sedang: [], opsional: []);
  }
  final tinggiEnd = (total / 3).ceil().clamp(0, total);
  final sedangEnd = (total * 2 / 3).ceil().clamp(tinggiEnd, total);
  return MkBandSplit(
    tinggi: mkPendukung.sublist(0, tinggiEnd),
    sedang: mkPendukung.sublist(tinggiEnd, sedangEnd),
    opsional: mkPendukung.sublist(sedangEnd, total),
  );
}
