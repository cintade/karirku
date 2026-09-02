import 'rekomendasi_karir_data.dart';

/// Engine utama proses rekomendasi karir, mengikuti activity diagram:
/// 1. Cek kelengkapan data tes
/// 2. Cocokkan aturan IF-THEN -> dapat kandidat (rule-based)
/// 3. Profile Matching (GAP -> bobot -> Core Factor [RIASEC+Sternberg]
///    + Secondary Factor [DISC])
/// 4. SAW -> % kesiapan akademik (dari data_akademik, BUKAN dari tes)
/// 5. Gabungkan 3 metode -> hasil akhir, simpan tiap tahap ke Firestore
///
/// ── PERUBAHAN ──
/// Bobot-bobot di bawah SEKARANG dibaca dari Firestore
/// `pengaturan_sistem/rekomendasi` (diatur admin lewat halaman Pengaturan
/// > Konfigurasi Rekomendasi), bukan lagi hardcode `static const`. Kalau
/// dokumen itu belum pernah dibuat admin, dipakai nilai default yang sama
/// seperti sebelumnya (60:40 dst) supaya perilaku sistem tidak berubah.
///
/// ── FIX (double-normalization SAW) ──
/// `hitungSaw()` sebelumnya membagi `DataAkademikItem.nilai` dengan
/// `_nilaiMaksimumAkademik` (default 4.0). Padahal `nilai` di situ SUDAH
/// dalam skala 0.0–1.0 (berasal dari `nilaiNormalisasi` yang dihitung di
/// `AkademikRepository.updateNilai()` / `NilaiHuruf.nilaiNormalisasi`).
/// Akibatnya nilai akademik yang sudah bagus (mis. 0.85 = 85%) dibagi 4
/// lagi jadi ~0.21, dan `persenSaw` yang dihasilkan jauh lebih kecil dari
/// seharusnya — menurunkan `skorAkhir` semua kandidat secara sistematis.
/// Sekarang `hitungSaw()` memakai `nilai` apa adanya (di-clamp 0–1 untuk
/// jaga-jaga), sama seperti cara `AkademikRepository.hitungKesiapanSAW()`
/// menghitungnya. Field `_nilaiMaksimumAkademik` tetap dipertahankan (dan
/// tetap dibaca dari konfigurasi admin) supaya `PengaturanRekomendasi`
/// tidak perlu diubah, tapi sekarang sudah TIDAK dipakai di `hitungSaw()`.
class RekomendasiKarirEngine {
  final RekomendasiKarirRepository _repo;
  RekomendasiKarirEngine(this._repo);

  // Nilai default — dipakai kalau admin belum pernah menyimpan konfigurasi
  // di Firestore. HARUS SAMA dengan default di PengaturanRekomendasi
  // (admin panel) supaya konsisten.
  double _bobotProfileMatching = 0.6;
  double _bobotSaw = 0.4;
  double _bobotCoreFactor = 0.6;
  double _bobotSecondaryFactor = 0.4;

  // ── FIX ──
  // Field ini TIDAK lagi dipakai di hitungSaw() karena DataAkademikItem.nilai
  // sudah dalam skala 0.0–1.0 (lihat catatan FIX di atas). Tetap dibaca dari
  // konfigurasi admin (biar PengaturanRekomendasi tidak perlu diubah), hanya
  // sekadar tidak dipakai untuk perhitungan SAW lagi. Kalau suatu saat ada
  // sumber nilai akademik lain yang skalanya BUKAN 0–1 (misal IPK 0–4),
  // field ini bisa dipakai lagi di titik itu.
  // ignore: unused_field
  double _nilaiMaksimumAkademik = 4.0;

  // Tabel konversi GAP -> bobot nilai (standar Profile Matching / Kusrini).
  // Ini TIDAK dibuat configurable karena merupakan standar baku metode,
  // bukan parameter kebijakan seperti bobot 60:40.
  static const Map<int, double> _tabelBobotGap = {
    0: 5.0,
    1: 4.5,
    -1: 4.0,
    2: 3.5,
    -2: 3.0,
    3: 2.5,
    -3: 2.0,
    4: 1.5,
    -4: 1.0,
  };

  double _bobotDariGap(double gap) {
    final gapInt = gap.round().clamp(-4, 4);
    return _tabelBobotGap[gapInt] ?? 1.0;
  }

  /// Ambil konfigurasi bobot terbaru dari Firestore. Dipanggil di awal
  /// `prosesRekomendasi()` supaya selalu pakai nilai terkini tiap admin
  /// mengubahnya, tanpa perlu update aplikasi mobile.
  ///
  /// Sengaja dibungkus try-catch: kalau baca `pengaturan_sistem/rekomendasi`
  /// gagal karena apapun (rule belum di-set, dokumen belum ada, offline,
  /// dll), JANGAN sampai seluruh proses rekomendasi mahasiswa ikut gagal.
  /// Lebih baik tetap jalan pakai nilai default 60:40 daripada mahasiswa
  /// tidak dapat rekomendasi sama sekali.
  Future<void> _muatKonfigurasi() async {
    try {
      final konfig = await _repo.getKonfigurasiRekomendasi();
      _bobotProfileMatching = konfig.bobotProfileMatching;
      _bobotSaw = konfig.bobotSaw;
      _bobotCoreFactor = konfig.bobotCoreFactor;
      _bobotSecondaryFactor = konfig.bobotSecondaryFactor;
      _nilaiMaksimumAkademik = konfig.nilaiMaksimumAkademik;
    } catch (e) {
      // Silent fallback ke nilai default yang sudah di-set di field class.
      // ignore: avoid_print
      print('Gagal memuat konfigurasi rekomendasi, pakai default: $e');
    }
  }

  double _rataBobotGap({
    required Map<String, double> skorNormal,
    required List<String> idealMemberOf,
  }) {
    if (skorNormal.isEmpty) return 0.0;
    final gaps = skorNormal.entries.map((e) {
      final ideal = idealMemberOf.contains(e.key) ? 5.0 : 3.0;
      return _bobotDariGap(e.value - ideal);
    }).toList();
    return gaps.reduce((a, b) => a + b) / gaps.length;
  }

  // ───────────────────────────────────────────────────────────────────────
  // STEP 1 — cek kelengkapan data tes.
  // ───────────────────────────────────────────────────────────────────────
  Future<String?> cekKelengkapanData(String uid) async {
    if (await _repo.getHasilRiasec(uid) == null) return 'RIASEC';
    if (await _repo.getHasilDisc(uid) == null) return 'DISC';
    if (await _repo.getHasilSternberg(uid) == null) return 'Sternberg';
    return null; // null = lengkap
  }

  // ───────────────────────────────────────────────────────────────────────
  // STEP 2 — Rule-Based: cocokkan hasil tes user ke semua aturan IF-THEN,
  // hasilkan 3 kandidat profesi teratas (unik per karir, berdasar prioritas).
  // ───────────────────────────────────────────────────────────────────────
  List<AturanRekomendasi> cocokkanAturan({
    required HasilRiasec riasec,
    required HasilDisc disc,
    required HasilSternberg stern,
    required String jenjangUser,
    required List<AturanRekomendasi> semuaAturan,
  }) {
    final userRiasecTypes = riasec.tipeDominanList;
    final userDiscTypes = [disc.tipeDominan];
    final userBakatTypes = [stern.dominan];

    final cocok = <AturanRekomendasi>[];
    for (final aturan in semuaAturan) {
      final matchRiasec = aturan.tipeRiasec.isEmpty ||
          aturan.tipeRiasec.any((t) => userRiasecTypes.contains(t));
      final matchDisc = aturan.tipeDisc.isEmpty ||
          aturan.tipeDisc.any((t) => userDiscTypes.contains(t));
      final matchBakat = aturan.kategoriBakat.isEmpty ||
          aturan.kategoriBakat.any((b) => userBakatTypes.contains(b));
      final matchJenjang = aturan.jenjangPendidikan.isEmpty ||
          aturan.jenjangPendidikan.contains(jenjangUser);

      if (matchRiasec && matchDisc && matchBakat && matchJenjang) {
        cocok.add(aturan);
      }
    }

    cocok.sort((a, b) => a.prioritas.compareTo(b.prioritas));
    final seen = <String>{};
    final top3 = <AturanRekomendasi>[];
    for (final a in cocok) {
      if (seen.add(a.krId)) top3.add(a);
      if (top3.length == 3) break;
    }
    return top3;
  }

  // ───────────────────────────────────────────────────────────────────────
  // STEP 3 — Profile Matching untuk 1 kandidat karir.
  // Core Factor = rata-rata bobot GAP RIASEC + rata-rata bobot GAP
  // Sternberg. Secondary Factor = rata-rata bobot GAP DISC.
  // ───────────────────────────────────────────────────────────────────────
  double hitungProfileMatching({
    required HasilRiasec riasec,
    required HasilDisc disc,
    required HasilSternberg stern,
    required AturanRekomendasi aturan,
  }) {
    final riasecAvg = _rataBobotGap(
      skorNormal: riasec.skorNormal,
      idealMemberOf: aturan.tipeRiasec,
    );
    final sternAvg = _rataBobotGap(
      skorNormal: stern.skorNormal,
      idealMemberOf: aturan.kategoriBakat,
    );
    final coreFactor = (riasecAvg + sternAvg) / 2;

    final secondaryFactor = _rataBobotGap(
      skorNormal: disc.skorNormal,
      idealMemberOf: aturan.tipeDisc,
    );

    final total = (coreFactor * _bobotCoreFactor) +
        (secondaryFactor * _bobotSecondaryFactor);
    return (total / 5.0) * 100;
  }

  // ───────────────────────────────────────────────────────────────────────
  // STEP 4 — SAW untuk % kesiapan akademik 1 kandidat karir. Sumbernya
  // data_akademik (input manual mahasiswa), BUKAN tes psikologi.
  //
  // ── FIX ──
  // `DataAkademikItem.nilai` SUDAH dalam skala 0.0–1.0 ... (lihat catatan lama di atas)
  //
  // ── BARU: sertifikasi uji kompetensi (opsional) ──
  // `sertifikasiUser` & `bobotSertifikasiPendukung` bersifat OPSIONAL.
  // Kalau kosong (default), hasil hitung SAMA PERSIS seperti sebelum
  // fitur sertifikasi ada — jadi tidak ada karir lama yang skornya
  // bergeser cuma gara-gara fitur ini di-deploy.
  //
  // Sertifikasi HANYA menambah totalTerbobot & totalBobot kalau:
  //  1. mahasiswa LULUS skema itu, DAN
  //  2. skema itu ADA di bobotSertifikasiPendukung (artinya relevan utk
  //     karir ini — datanya berasal dari field 'sertifikasi_pendukung'
  //     pada dokumen karir, format sama seperti 'mk_pendukung').
  // Kalau salah satu syarat tidak terpenuhi, entri itu di-SKIP TOTAL,
  // bukan dihitung sebagai kontribusi 0 — supaya mahasiswa yang belum
  // ikut uji kompetensi tidak dirugikan skornya (fitur betul-betul
  // opsional, konsisten dengan AkademikRepository.hitungKesiapanSAW()).
  // ───────────────────────────────────────────────────────────────────────
  double hitungSaw({
    required List<DataAkademikItem> dataAkademikUser,
    required List<String> mkPendukung,
    List<SertifikasiUserItem> sertifikasiUser = const [],
    Map<String, double> bobotSertifikasiPendukung = const {},
  }) {
    if (mkPendukung.isEmpty && bobotSertifikasiPendukung.isEmpty) return 0.0;

    double totalTerbobot = 0;
    double totalBobot = 0;

    if (mkPendukung.isNotEmpty) {
      final bobotPerMk = 1.0 / mkPendukung.length;
      for (final mk in mkPendukung) {
        final match = dataAkademikUser.where((d) => d.namaMk == mk);
        final nilai = match.isEmpty ? 0.0 : match.first.nilai; // sudah 0.0–1.0
        final normalisasi = nilai.clamp(0.0, 1.0);
        totalTerbobot += normalisasi * bobotPerMk;
        totalBobot += bobotPerMk;
      }
    }

    // BARU: kontribusi sertifikasi — lihat penjelasan di komentar atas method.
    for (final sert in sertifikasiUser) {
      if (!sert.sudahLulus) continue;
      final bobot = bobotSertifikasiPendukung[sert.skemaKey];
      if (bobot == null) continue;
      totalTerbobot +=
          1.0 * bobot; // lulus = kontribusi penuh (setara nilai 1.0)
      totalBobot += bobot;
    }

    if (totalBobot == 0) return 0.0;
    return (totalTerbobot / totalBobot) * 100;
  }

  // ───────────────────────────────────────────────────────────────────────
  // ORCHESTRATOR
  // ───────────────────────────────────────────────────────────────────────
  Future<List<RekomendasiKarirItem>> prosesRekomendasi({
    required String uid,
    required String jenjangUser,
  }) async {
    // 0. Muat konfigurasi bobot terbaru dari admin (Firestore).
    await _muatKonfigurasi();

    // 1. Cek kelengkapan
    final kurang = await cekKelengkapanData(uid);
    if (kurang != null) {
      throw Exception('Data tes belum lengkap: tes $kurang belum dikerjakan');
    }

    final riasec = await _repo.getHasilRiasec(uid);
    final disc = await _repo.getHasilDisc(uid);
    final stern = await _repo.getHasilSternberg(uid);
    final dataAkademik = await _repo.getDataAkademik(uid);
    // BARU: sertifikasi opsional — list bisa kosong, itu valid.
    final sertifikasiUser = await _repo.getSertifikasiUser(uid);
    final semuaAturan = await _repo.getSemuaAturan();

    // 2. Rule-based -> 3 kandidat
    final kandidat = cocokkanAturan(
      riasec: riasec!,
      disc: disc!,
      stern: stern!,
      jenjangUser: jenjangUser,
      semuaAturan: semuaAturan,
    );

    if (kandidat.isEmpty) {
      throw Exception('Tidak ditemukan aturan yang cocok dengan profil kamu');
    }

    await _repo.simpanKandidatProfesi(
        uid, kandidat.map((k) => k.krId).toList());

    // 3 & 4. Profile Matching + SAW untuk tiap kandidat
    final hasilAkhir = <RekomendasiKarirItem>[];
    final rankingPm = <Map<String, dynamic>>[];
    final hasilSawList = <Map<String, dynamic>>[];

    for (final aturan in kandidat) {
      final karirData = await _repo.getKarir(aturan.krId);
      if (karirData == null) continue;

      final skorPm = hitungProfileMatching(
        riasec: riasec,
        disc: disc,
        stern: stern,
        aturan: aturan,
      );
      rankingPm.add({'karir_id': aturan.krId, 'skor': skorPm});

      final mkPendukung = List<String>.from(karirData['mk_pendukung'] ?? []);

      // BARU: 'sertifikasi_pendukung' pada dokumen karir — format sama
      // seperti 'mk_pendukung' tapi berupa Map<skemaKey, bobot> karena
      // tiap skema bisa punya bobot dukungan berbeda ke karir ini.
      // Contoh dokumen karir: { ..., "sertifikasi_pendukung": { "webDeveloper": 0.6 } }
      // Kalau field ini tidak ada / kosong -> perilaku identik dgn sebelum
      // fitur sertifikasi ada.
      final sertifikasiPendukungRaw =
          karirData['sertifikasi_pendukung'] as Map<String, dynamic>? ?? {};
      final bobotSertifikasiPendukung = sertifikasiPendukungRaw.map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      );

      final persenSaw = hitungSaw(
        dataAkademikUser: dataAkademik,
        mkPendukung: mkPendukung,
        sertifikasiUser: sertifikasiUser,
        bobotSertifikasiPendukung: bobotSertifikasiPendukung,
      );
      hasilSawList.add({'karir_id': aturan.krId, 'persen': persenSaw});

      final skorAkhir =
          (skorPm * _bobotProfileMatching) + (persenSaw * _bobotSaw);

      hasilAkhir.add(RekomendasiKarirItem(
        karirId: aturan.krId,
        namaKarir: karirData['nama'] ?? '',
        emoji: karirData['emoji'] ?? '💼',
        skorProfileMatching: skorPm,
        persenKesiapanAkademik: persenSaw,
        skorAkhir: skorAkhir,
        labelKecocokan:
            '${riasec.tipeDominan} · ${disc.tipeDominan} · ${stern.dominan}',
      ));
    }

    hasilAkhir.sort((a, b) => b.skorAkhir.compareTo(a.skorAkhir));

    await _repo.simpanRankingProfileMatching(uid, rankingPm);
    await _repo.simpanHasilSaw(uid, hasilSawList);
    await _repo.simpanRekomendasiFinal(uid, hasilAkhir);

    return hasilAkhir;
  }
}
