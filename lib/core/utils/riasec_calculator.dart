import '../constants/firebase_constants.dart';

/// riasec_calculator.dart
///
/// Perhitungan skor RIASEC dengan menggabungkan dua metode:
/// 1. Paired Comparison (forced-choice)  -> menang = +5, kalah = +0
/// 2. Skala Likert (1-5)
///
/// ─────────────────────────────────────────────────────────────────────────
/// RUMUS (SESUAI SHEET "Pengujian_RIASEC_Sesuai_Calculator.xlsx")
/// ─────────────────────────────────────────────────────────────────────────
/// PAIRED (per dimensi):
///   skorPaired_d = jumlahMenang_d × 5   (kalah tidak menambah apa pun, +0)
///
/// LIKERT (per dimensi):
///   totalLikert_d = jumlah semua skor Likert (1-5) untuk dimensi itu
///   (TIDAK dirata-rata; jika satu dimensi punya lebih dari satu soal
///   Likert, skornya akan terakumulasi/menumpuk, mis. 2 soal bisa sampai
///   10, 3 soal bisa sampai 15, dst.)
///
/// GABUNGAN (per dimensi):
///   skorAkhir_d = (skorPaired_d + totalLikert_d) / 2
///
/// NORMALISASI (untuk ditampilkan sebagai %):
///   hasilAkhir_d = skorAkhir_d / MAX(skorAkhir semua dimensi orang itu) × 100
///
/// ─────────────────────────────────────────────────────────────────────────
/// CATATAN PENYEDERHANAAN (dibanding versi sebelumnya)
/// ─────────────────────────────────────────────────────────────────────────
/// Versi sebelumnya menyimpan juga `jumlahBanding` (berapa kali dimensi itu
/// ikut dibandingkan di Paired Comparison) dan `jumlahSoal` (berapa soal
/// Likert yang terjawab per dimensi). Kedua angka itu TIDAK PERNAH dipakai
/// di hitungSkorGabungan() -- persis seperti kolom "Banding/Dimensi",
/// "SoalLikert/Dimensi", "Jml Soal Paired/Likert", dan "Bobot Paired/Likert"
/// di sheet Excel, yang sudah dihapus karena sifatnya cuma informasi dan
/// berpotensi bikin bingung (terkesan ikut memengaruhi skor, padahal tidak).
/// Field-field itu sekarang dihapus dari kode ini juga, supaya kode dan
/// spreadsheet ini benar-benar 1:1 dan tidak ada bagian "mati" yang
/// menyesatkan pembaca.
///
/// Catatan skala tetap berlaku: karena totalLikert bisa terakumulasi (tidak
/// dibatasi 1-5), dimensi dengan soal Likert lebih banyak berpotensi
/// mendapat skor lebih tinggi hanya karena jumlah soalnya lebih banyak,
/// bukan karena responnya lebih kuat. Pastikan jumlah soal Likert per
/// dimensi seimbang (sama rata) agar perbandingan antar dimensi tetap adil.

class RiasecCalculator {
  static const List<String> _dims = ['R', 'I', 'A', 'S', 'E', 'C'];

  /// Bobot untuk metode Paired Comparison.
  static const int bobotMenang = 5;
  static const int bobotKalah = 0;

  /// Hitung skor Paired Comparison per dimensi (menang × 5, kalah = +0).
  ///
  /// [pairedAnswers] list of:
  ///   { 'chosen_riasec': 'R', 'not_chosen_riasec': 'I' }
  static Map<String, int> hitungSkorPaired(
    List<Map<String, dynamic>> pairedAnswers,
  ) {
    final skor = {for (final d in _dims) d: 0};

    for (final answer in pairedAnswers) {
      final String? dipilih = answer['chosen_riasec'];
      final String? tidakDipilih = answer['not_chosen_riasec'];

      // Dimensi yang dipilih (menang) → +5.
      if (dipilih != null && skor.containsKey(dipilih)) {
        skor[dipilih] = skor[dipilih]! + bobotMenang;
      }

      // Dimensi yang tidak dipilih (kalah) → +0.
      if (tidakDipilih != null && skor.containsKey(tidakDipilih)) {
        skor[tidakDipilih] = skor[tidakDipilih]! + bobotKalah;
      }
    }

    return skor;
  }

  /// Hitung total skor Likert mentah per dimensi (diakumulasi, bukan
  /// dirata-rata).
  ///
  /// [likertAnswers] list of:
  ///   { 'tipe_riasec': 'R', 'skor': 4 }   // skor 1-5
  static Map<String, int> hitungSkorLikert(
    List<Map<String, dynamic>> likertAnswers,
  ) {
    final totalSkor = {for (final d in _dims) d: 0};

    for (final answer in likertAnswers) {
      final String? tipe = answer['tipe_riasec'];
      final int? nilai = answer['skor'];
      if (tipe != null && nilai != null && totalSkor.containsKey(tipe)) {
        totalSkor[tipe] = totalSkor[tipe]! + nilai;
      }
    }

    return totalSkor;
  }

  /// Gabungkan skor Paired & total Likert (tanpa dirata-rata) sesuai rumus:
  ///   skorAkhir_d = (skorPaired_d + totalLikert_d) / 2
  static Map<String, double> hitungSkorGabungan({
    required Map<String, int> skorPaired,
    required Map<String, int> totalLikert,
  }) {
    return {
      for (final d in _dims) d: (skorPaired[d]! + totalLikert[d]!) / 2,
    };
  }

  /// Entry point utama — dari jawaban mentah sampai skor akhir per dimensi.
  static Map<String, double> calculateScores({
    required List<Map<String, dynamic>> pairedAnswers,
    required List<Map<String, dynamic>> likertAnswers,
  }) {
    final skorPaired = hitungSkorPaired(pairedAnswers);
    final totalLikert = hitungSkorLikert(likertAnswers);

    return hitungSkorGabungan(
      skorPaired: skorPaired,
      totalLikert: totalLikert,
    );
  }

  /// Dapatkan tipe RIASEC dominan (top 3), diurutkan dari skor tertinggi.
  static List<String> getDominantTypes(Map<String, double> scores) {
    final sorted = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).map((e) => e.key).toList();
  }

  /// Nama lengkap dimensi RIASEC.
  static String getDimensionName(String type) {
    const names = {
      'R': 'Realistic',
      'I': 'Investigative',
      'A': 'Artistic',
      'S': 'Social',
      'E': 'Enterprising',
      'C': 'Conventional',
    };
    return names[type] ?? type;
  }

  /// Normalisasi skor ke persen (0-100) relatif terhadap skor tertinggi
  /// pada hasil orang itu sendiri. Berguna untuk visualisasi profil
  /// (mis. radar chart), BUKAN untuk perbandingan absolut antar orang.
  static Map<String, double> normalizeScores(Map<String, double> scores) {
    final maxScore = scores.values.reduce((a, b) => a > b ? a : b);
    if (maxScore == 0) return {for (final k in scores.keys) k: 0.0};
    return scores.map((k, v) => MapEntry(k, (v / maxScore) * 100));
  }
}
