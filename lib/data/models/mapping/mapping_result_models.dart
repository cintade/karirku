import 'karir_model.dart';
import 'mata_kuliah_model.dart';

/// Hasil perhitungan kecocokan satu karir terhadap MK yang sudah dipilih
/// user (dipakai di layar "Profesi Relevan Kamu").
class KarirMatchResult {
  final Karir karir;
  final int matchedTinggi;
  final int totalTinggi;
  final int matchedOverall;
  final int totalOverall;

  KarirMatchResult({
    required this.karir,
    required this.matchedTinggi,
    required this.totalTinggi,
    required this.matchedOverall,
    required this.totalOverall,
  });

  /// Persen yang ditampilkan di card daftar profesi & gauge utama —
  /// berbasis MK prioritas TINGGI saja (dianggap MK "inti").
  double get percent => totalTinggi == 0 ? 0 : (matchedTinggi / totalTinggi) * 100;

  bool get siap => percent >= 70;
}

/// Satu baris MK pendukung pada layar "MK Pendukung", lengkap dengan
/// status (sudah/​belum diambil user) dan pita prioritasnya.
class MkPendukungItem {
  final String nama; // nama MK (sumber: array mk_pendukung)
  final MataKuliah? mataKuliah; // detail lengkap, null kalau nama tidak match di collection mata_kuliah
  final String band; // 'tinggi' | 'sedang' | 'opsional'
  final bool selesai;

  MkPendukungItem({
    required this.nama,
    required this.mataKuliah,
    required this.band,
    required this.selesai,
  });
}

/// Ringkasan kesiapan menuju satu karir (dipakai di layar "MK Pendukung").
class KesiapanDetail {
  final List<MkPendukungItem> tinggi;
  final List<MkPendukungItem> sedang;
  final List<MkPendukungItem> opsional;
  final int matchedWajib; // tinggi + sedang yang sudah selesai
  final int totalWajib; // tinggi + sedang
  final int opsionalBelum;

  KesiapanDetail({
    required this.tinggi,
    required this.sedang,
    required this.opsional,
    required this.matchedWajib,
    required this.totalWajib,
    required this.opsionalBelum,
  });

  double get percent => totalWajib == 0 ? 0 : (matchedWajib / totalWajib) * 100;
}
