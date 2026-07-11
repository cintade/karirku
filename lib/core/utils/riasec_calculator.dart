import '../constants/firebase_constants.dart';

/// Perhitungan skor RIASEC — REVISI
///
/// ─────────────────────────────────────────────────────────────────────────
/// LATAR BELAKANG PERBAIKAN
/// ─────────────────────────────────────────────────────────────────────────
/// Versi lama menggabungkan skor Paired Comparison (forced-choice) dan skor
/// Skala Likert dengan cara yang sama: membagi skor tiap dimensi dengan
/// TOTAL skor 6 dimensi. Untuk Paired, total itu memang konstan (karena
/// forced-choice secara desain selalu membagi poin tetap ke 2 dari 6
/// dimensi per soal) — sifat ini disebut IPSATIVE data.
///
/// Namun untuk Likert, total 6 dimensi TIDAK konstan — nilainya bergantung
/// pada jawaban orang tersebut (bisa 30–150 untuk 30 soal skala 1–5).
/// Membagi skor Likert dengan total yang berubah-ubah ini memaksa data
/// Likert (yang seharusnya NORMATIVE / berskala absolut) ikut menjadi
/// ipsative, sehingga kehilangan informasi level minat absolut seseorang.
///
/// Ini adalah isu yang sudah lama didokumentasikan dalam literatur
/// psikometri dan masih terus dikonfirmasi oleh riset terbaru:
///   • Hicks, L. E. (1970). Psychological Bulletin, 74(3), 167–184.
///     → Skor ipsative menghasilkan interkorelasi antar-dimensi yang bias
///       negatif dan validitas kriteria rata-rata mendekati nol.
///   • Brown, A., & Maydeu-Olivares, A. (2011/2013). Psychological Methods,
///     18(1), 36–52. https://doi.org/10.1037/a0030641
///   • Frick, S., Brown, A., & Wetzel, E. (2023). Multivariate Behavioral
///     Research, 58(1), 1–29. https://doi.org/10.1080/00273171.2021.1938960
///   • Walton, K. E., Cherkasova, L., & Roberts, R. D. (2020). Assessment,
///     27(4), 706–718. https://doi.org/10.1177/1073191119843585
///   • Schulte, N., Holling, H., & Bürkner, P. C. (2021). Educational and
///     Psychological Measurement, 81(2), 262–289.
///     https://doi.org/10.1177/0013164420934861
///
/// ─────────────────────────────────────────────────────────────────────────
/// FORMULA BARU (ringkas — detail & contoh angka ada di dokumen terpisah)
/// ─────────────────────────────────────────────────────────────────────────
/// PAIRED (tally menang murni, bukan +5/+1):
///   winCount_d      = jumlah menang dimensi d (menang → +1, kalah → +0)
///   jumlahBanding_d = jumlah total perbandingan yang melibatkan dimensi d
///   persenPaired_d  = (winCount_d / jumlahBanding_d) × 100
///
/// LIKERT (normalisasi min–max TETAP, bukan total dinamis):
///   skorLikert_d = jumlah skor mentah (1–5) dari semua soal dimensi d
///   min_d        = jumlahSoal_d × 1   (skor minimum teoritis, konstan)
///   maks_d       = jumlahSoal_d × 5   (skor maksimum teoritis, konstan)
///   persenLikert_d = ((skorLikert_d − min_d) / (maks_d − min_d)) × 100
///
/// GABUNGAN (weighted berdasarkan jumlah soal, bukan 50/50 tanpa dasar):
///   bobotPaired  = jumlahSoalPaired / totalSoal   (mis. 15/45 = 0.333)
///   bobotLikert  = jumlahSoalLikert / totalSoal   (mis. 30/45 = 0.667)
///   skorGabungan_d = round(bobotPaired × persenPaired_d
///                        + bobotLikert × persenLikert_d)
///
///   Rata-rata sederhana (50/50) masih tersedia sebagai opsi eksplisit via
///   [WeightingMode.equal] bila memang diinginkan, tapi default yang
///   direkomendasikan adalah [WeightingMode.itemCount].
/// Wadah hasil tally mentah Paired Comparison: jumlah menang per dimensi
/// dan jumlah total perbandingan yang melibatkan tiap dimensi.
class PairedRaw {
  final Map<String, int> menang;
  final Map<String, int> jumlahBanding;
  const PairedRaw({required this.menang, required this.jumlahBanding});
}

/// Wadah hasil tally mentah Likert: skor mentah per dimensi dan jumlah
/// soal yang dijawab per dimensi.
class LikertRaw {
  final Map<String, int> skor;
  final Map<String, int> jumlahSoal;
  const LikertRaw({required this.skor, required this.jumlahSoal});
}

class RiasecCalculator {
  static const List<String> _dims = ['R', 'I', 'A', 'S', 'E', 'C'];

  /// Mode pembobotan untuk menggabungkan skor Paired & Likert.
  ///
  /// - [itemCount] (default, direkomendasikan): bobot proporsional terhadap
  ///   jumlah soal tiap metode. Sesuai prinsip Classical Test Theory bahwa
  ///   subtes dengan lebih banyak item cenderung lebih reliabel
  ///   (lih. Spearman–Brown prophecy formula), sehingga selayaknya
  ///   diberi bobot lebih besar dalam skor komposit.
  /// - [equal]: rata-rata sederhana 50/50, dipakai hanya bila secara
  ///   eksplisit diinginkan (mis. dua metode dianggap setara pentingnya
  ///   secara konsep, terlepas dari jumlah soal).
  ///
  /// Catatan: bobot ideal seharusnya dihitung dari reliabilitas aktual
  /// (mis. Cronbach's alpha) tiap subtes berdasarkan data uji coba/pilot.
  /// Pembobotan jumlah-soal di sini adalah proxy praktis yang tetap lebih
  /// defensible dibanding 50/50 tanpa dasar apa pun.
  // ignore: constant_identifier_names
  static const int equal = 0;
  // ignore: constant_identifier_names
  static const int itemCount = 1;

  /// Hitung skor paired: jumlah KEMENANGAN murni per dimensi (tally 1/0),
  /// beserta jumlah total perbandingan yang melibatkan tiap dimensi
  /// (dipakai sebagai denominator tetap, bukan total dinamis).
  ///
  /// [pairedAnswers] list of:
  ///   { 'chosen_riasec': 'R', 'not_chosen_riasec': 'I' }
  ///
  /// Mengembalikan record (skorMenang, jumlahPerbandingan) per dimensi.
  static PairedRaw hitungSkorPaired(List<Map<String, dynamic>> pairedAnswers) {
    final menang = {for (final d in _dims) d: 0};
    final jumlahBanding = {for (final d in _dims) d: 0};

    for (final answer in pairedAnswers) {
      final String? dipilih = answer['chosen_riasec'];
      final String? tidakDipilih = answer['not_chosen_riasec'];

      // Dimensi yang dipilih → +1 kemenangan.
      if (dipilih != null && menang.containsKey(dipilih)) {
        menang[dipilih] = menang[dipilih]! + 1;
      }
      // Dimensi yang tidak dipilih TIDAK diberi poin (0), sesuai tally
      // klasik paired-comparison — bukan poin konsolasi seperti versi lama.

      // Kedua dimensi yang dibandingkan sama-sama menambah "jumlah
      // perbandingan" (dipakai sebagai denominator per-dimensi).
      if (dipilih != null && jumlahBanding.containsKey(dipilih)) {
        jumlahBanding[dipilih] = jumlahBanding[dipilih]! + 1;
      }
      if (tidakDipilih != null && jumlahBanding.containsKey(tidakDipilih)) {
        jumlahBanding[tidakDipilih] = jumlahBanding[tidakDipilih]! + 1;
      }
    }

    return PairedRaw(menang: menang, jumlahBanding: jumlahBanding);
  }

  /// Hitung skor likert: skor mentah per dimensi beserta jumlah soal yang
  /// dijawab per dimensi (dipakai untuk menentukan min/maks TETAP,
  /// bukan total dinamis dari jawaban user).
  ///
  /// [likertAnswers] list of:
  ///   { 'tipe_riasec': 'R', 'skor': 4 }
  static LikertRaw hitungSkorLikert(List<Map<String, dynamic>> likertAnswers) {
    final skor = {for (final d in _dims) d: 0};
    final jumlahSoal = {for (final d in _dims) d: 0};

    for (final answer in likertAnswers) {
      final String? tipe = answer['tipe_riasec'];
      final int? nilai = answer['skor'];
      if (tipe != null && nilai != null && skor.containsKey(tipe)) {
        skor[tipe] = skor[tipe]! + nilai;
        jumlahSoal[tipe] = jumlahSoal[tipe]! + 1;
      }
    }

    return LikertRaw(skor: skor, jumlahSoal: jumlahSoal);
  }

  /// Ubah skor Paired mentah menjadi persentase 0–100 per dimensi,
  /// dinormalisasi terhadap jumlah perbandingan (denominator TETAP per
  /// dimensi, bukan total dinamis 6 dimensi).
  static Map<String, int> persenPaired(
    Map<String, int> menang,
    Map<String, int> jumlahBanding,
  ) {
    return {
      for (final d in _dims)
        d: jumlahBanding[d]! > 0
            ? ((menang[d]! / jumlahBanding[d]!) * 100).round()
            : 0,
    };
  }

  /// Ubah skor Likert mentah menjadi persentase 0–100 per dimensi lewat
  /// normalisasi min–max TETAP (min = jumlahSoal×1, maks = jumlahSoal×5),
  /// BUKAN dibagi total dinamis seperti versi lama. Ini menjaga skor
  /// Likert tetap bersifat normative (skala absolut), bukan ipsative.
  static Map<String, int> persenLikert(
    Map<String, int> skorLikert,
    Map<String, int> jumlahSoal,
  ) {
    return {
      for (final d in _dims)
        d: _persenLikertDimensi(skorLikert[d]!, jumlahSoal[d]!),
    };
  }

  static int _persenLikertDimensi(int skorD, int jumlahSoalD) {
    if (jumlahSoalD == 0) return 0;
    final minD = jumlahSoalD * 1;
    final maksD = jumlahSoalD * 5;
    final rentang = maksD - minD;
    if (rentang == 0) return 0;
    return (((skorD - minD) / rentang) * 100).clamp(0, 100).round();
  }

  /// Gabungkan persenPaired & persenLikert menjadi skor akhir 0–100.
  ///
  /// [mode] default [itemCount]: bobot proporsional jumlah soal tiap
  /// metode (lebih akurat & berdasar). Gunakan [equal] untuk rata-rata
  /// sederhana 50/50.
  static Map<String, int> hitungSkorGabungan({
    required Map<String, int> persenPairedMap,
    required Map<String, int> persenLikertMap,
    int jumlahSoalPaired = 15,
    int jumlahSoalLikert = 30,
    int mode = itemCount,
  }) {
    double bobotPaired = 0.5;
    double bobotLikert = 0.5;

    if (mode == itemCount) {
      final total = jumlahSoalPaired + jumlahSoalLikert;
      if (total > 0) {
        bobotPaired = jumlahSoalPaired / total;
        bobotLikert = jumlahSoalLikert / total;
      }
    }

    return {
      for (final d in _dims)
        d: ((bobotPaired * persenPairedMap[d]!) +
                (bobotLikert * persenLikertMap[d]!))
            .round(),
    };
  }

  /// Entry point utama — mengembalikan skor gabungan 0–100 per dimensi.
  ///
  /// [mode]: [RiasecCalculator.itemCount] (default, direkomendasikan) atau
  /// [RiasecCalculator.equal] untuk rata-rata sederhana 50/50.
  static Map<String, int> calculateScores({
    required List<Map<String, dynamic>> pairedAnswers,
    required List<Map<String, dynamic>> likertAnswers,
    int mode = itemCount,
  }) {
    final paired = hitungSkorPaired(pairedAnswers);
    final likert = hitungSkorLikert(likertAnswers);

    final persenP = persenPaired(paired.menang, paired.jumlahBanding);
    final persenL = persenLikert(likert.skor, likert.jumlahSoal);

    return hitungSkorGabungan(
      persenPairedMap: persenP,
      persenLikertMap: persenL,
      jumlahSoalPaired: pairedAnswers.length,
      jumlahSoalLikert: likertAnswers.length,
      mode: mode,
    );
  }

  /// Dapatkan tipe RIASEC dominan (top 3)
  static List<String> getDominantTypes(Map<String, int> scores) {
    final sorted = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).map((e) => e.key).toList();
  }

  /// Nama lengkap dimensi RIASEC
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

  /// Normalisasi skor ke persen (0–100) relatif terhadap skor tertinggi
  /// pada hasil orang itu sendiri. Berguna untuk visualisasi profil
  /// (mis. radar chart), BUKAN untuk perbandingan absolut antar orang.
  static Map<String, double> normalizeScores(Map<String, int> scores) {
    final maxScore = scores.values.reduce((a, b) => a > b ? a : b);
    if (maxScore == 0) return {for (var k in scores.keys) k: 0.0};
    return scores.map((k, v) => MapEntry(k, (v / maxScore) * 100));
  }
}
