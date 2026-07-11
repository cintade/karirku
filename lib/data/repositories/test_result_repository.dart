import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/repositories/roadmap/roadmap_repository.dart';

/// Ringkasan hasil tes (RIASEC, Bakat, DISC) + statistik karir user.
///
/// CATATAN PERBAIKAN (sinkronisasi Profil):
/// Sebelumnya data ini dibaca dari collection 'test_results', TAPI tidak
/// ada satu pun bagian aplikasi yang pernah MENULIS ke collection itu
/// setelah user selesai tes -- jadi di halaman Profil selalu tampil
/// "0%" / "-" walau user sudah mengerjakan RIASEC/Bakat/DISC dan sudah
/// dapat rekomendasi karir.
///
/// Sekarang TestResultRepository.getResultByUid() mengambil data LANGSUNG
/// dan LIVE dari collection yang benar-benar diisi oleh masing-masing
/// fitur tes, tanpa perlu proses sinkronisasi tambahan:
///   - hasil_riasec/{uid}        -> field tipe_dominan      (riasecCode)
///   - hasil_bakat/{uid}         -> field kategori_hasil    (bakatDominan)
///   - hasil_disc/{uid}          -> field tipe_dominan      (discCode)
///   - rekomendasi_karir/{uid}   -> kandidat teratas        (matchScore,
///                                   kesiapanAkademik), diisi oleh
///                                   RekomendasiKarirEngine.prosesRekomendasi()
/// Kalau salah satu collection belum ada dokumennya (user belum
/// mengerjakan tes terkait / belum sampai ke rekomendasi), field terkait
/// otomatis fallback ke nilai default (0 atau '-') seperti sebelumnya.
///
/// CATATAN PERBAIKAN #2 (sinkronisasi Roadmap):
/// Sama seperti kasus di atas, `roadmapCompleted`/`roadmapTotal` DULU
/// dibaca dari collection 'test_results' (_legacyCollection) via
/// saveRoadmapProgress(), padahal RoadmapMobileScreen tidak pernah
/// memanggil method itu -- jadi di Profil selalu tampil "0/5" walau
/// user sudah mencentang langkah roadmap di RoadmapMobileScreen.
///
/// Sekarang roadmapCompleted/roadmapTotal diambil LANGSUNG dan LIVE
/// lewat RoadmapRepository, persis sumber data yang sama yang dipakai
/// RoadmapMobileScreen:
///   1. roadmapRepo.streamRoadmapAktif(uid)       -> roadmap aktif user
///      (null kalau user belum pilih karir/roadmap belum dibuat)
///   2. roadmapRepo.streamLangkahByKarir(karierId) -> semua langkah utk
///      karir yang dipilih (roadmapTotal = jumlah langkah)
///   3. roadmapRepo.streamStatusLangkah(uid)       -> status tiap langkah
///      (roadmapCompleted = jumlah langkah dgn status 'selesai')
/// Kalau user belum punya roadmap aktif, field ini fallback ke default
/// (0/5) seperti sebelumnya. `saveRoadmapProgress()` & _legacyCollection
/// dipertahankan hanya untuk kompatibilitas mundur dan sudah tidak
/// dipakai lagi oleh getResultByUid().
class TestResultModel {
  final double
      matchScore; // 0-100, dari rekomendasi_karir (skor_akhir tertinggi)
  final double
      kesiapanAkademik; // 0-100, dari rekomendasi_karir (persen_kesiapan_akademik)
  final int roadmapCompleted; // contoh: 2
  final int roadmapTotal; // contoh: 5
  final String riasecCode; // contoh: "IR"
  final String bakatDominan; // contoh: "Analitis"
  final String discCode; // contoh: "D"

  TestResultModel({
    required this.matchScore,
    required this.kesiapanAkademik,
    required this.roadmapCompleted,
    required this.roadmapTotal,
    required this.riasecCode,
    required this.bakatDominan,
    required this.discCode,
  });

  /// State default sebelum user mengerjakan tes apa pun.
  factory TestResultModel.empty() => TestResultModel(
        matchScore: 0,
        kesiapanAkademik: 0,
        roadmapCompleted: 0,
        roadmapTotal: 5,
        riasecCode: '-',
        bakatDominan: '-',
        discCode: '-',
      );

  factory TestResultModel.fromMap(Map<String, dynamic> map) {
    return TestResultModel(
      matchScore: (map['matchScore'] ?? 0).toDouble(),
      kesiapanAkademik: (map['kesiapanAkademik'] ?? 0).toDouble(),
      roadmapCompleted: map['roadmapCompleted'] ?? 0,
      roadmapTotal: map['roadmapTotal'] ?? 5,
      riasecCode: map['riasecCode'] ?? '-',
      bakatDominan: map['bakatDominan'] ?? '-',
      discCode: map['discCode'] ?? '-',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'matchScore': matchScore,
      'kesiapanAkademik': kesiapanAkademik,
      'roadmapCompleted': roadmapCompleted,
      'roadmapTotal': roadmapTotal,
      'riasecCode': riasecCode,
      'bakatDominan': bakatDominan,
      'discCode': discCode,
    };
  }

  TestResultModel copyWith({
    double? matchScore,
    double? kesiapanAkademik,
    int? roadmapCompleted,
    int? roadmapTotal,
    String? riasecCode,
    String? bakatDominan,
    String? discCode,
  }) {
    return TestResultModel(
      matchScore: matchScore ?? this.matchScore,
      kesiapanAkademik: kesiapanAkademik ?? this.kesiapanAkademik,
      roadmapCompleted: roadmapCompleted ?? this.roadmapCompleted,
      roadmapTotal: roadmapTotal ?? this.roadmapTotal,
      riasecCode: riasecCode ?? this.riasecCode,
      bakatDominan: bakatDominan ?? this.bakatDominan,
      discCode: discCode ?? this.discCode,
    );
  }
}

/// Service untuk mengambil ringkasan hasil tes user secara live dari
/// collection hasil masing-masing tes + rekomendasi karir.
class TestResultRepository {
  static final TestResultRepository _instance =
      TestResultRepository._internal();
  factory TestResultRepository() => _instance;
  TestResultRepository._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Dipertahankan untuk kompatibilitas mundur (roadmap progress, kalau
  // ada bagian lain aplikasi yang menulis ke sini di kemudian hari).
  static const String _legacyCollection = 'test_results';

  /// Ambil ringkasan hasil tes user, digabung LIVE dari beberapa
  /// collection. Aman dipanggil kapan pun -- tiap bagian yang gagal/
  /// belum ada datanya otomatis fallback ke default, tidak melempar error.
  Future<TestResultModel> getResultByUid(String uid) async {
    // 1. Roadmap progress -> LIVE dari RoadmapRepository (roadmap aktif
    //    user + seluruh langkah utk karir yang dipilih + status tiap
    //    langkah), sumber data yang persis sama dengan yang dipakai
    //    RoadmapMobileScreen. Ganti dari collection 'test_results' yang
    //    tidak pernah ditulis oleh fitur Roadmap manapun.
    var result = TestResultModel.empty();
    try {
      final roadmapRepo = RoadmapRepository();
      final roadmap = await roadmapRepo.streamRoadmapAktif(uid).first;

      if (roadmap != null) {
        final semuaLangkah =
            await roadmapRepo.streamLangkahByKarir(roadmap.karierId).first;
        final statusMap = await roadmapRepo.streamStatusLangkah(uid).first;

        final selesaiCount =
            semuaLangkah.where((l) => statusMap[l.docId] == 'selesai').length;

        result = result.copyWith(
          roadmapCompleted: selesaiCount,
          roadmapTotal: semuaLangkah.length,
        );
      }
      // roadmap == null -> user belum pilih karir / roadmap belum dibuat,
      // biarkan default (0/5) dari TestResultModel.empty().
    } catch (_) {
      // Gagal ambil data roadmap (mis. offline) -> biarkan default.
    }

    // 2. RIASEC -> tipe_dominan, contoh "IR"
    try {
      final doc = await _firestore.collection('hasil_riasec').doc(uid).get();
      if (doc.exists) {
        final tipe = (doc.data()?['tipe_dominan'] as String?)?.trim();
        if (tipe != null && tipe.isNotEmpty) {
          result = result.copyWith(riasecCode: tipe);
        }
      }
    } catch (_) {}

    // 3. Bakat (Sternberg) -> kategori_hasil, contoh "Praktis-Figural".
    //    Ambil bagian dimensi saja ("Praktis") supaya ringkas di chip.
    try {
      final doc = await _firestore.collection('hasil_bakat').doc(uid).get();
      if (doc.exists) {
        final kategori = (doc.data()?['kategori_hasil'] as String?)?.trim();
        if (kategori != null && kategori.isNotEmpty) {
          final dimensi = kategori.split('-').first;
          result = result.copyWith(
            bakatDominan: dimensi.isEmpty ? kategori : dimensi,
          );
        }
      }
    } catch (_) {}

    // 4. DISC -> tipe_dominan, contoh "D"
    try {
      final doc = await _firestore.collection('hasil_disc').doc(uid).get();
      if (doc.exists) {
        final tipe = (doc.data()?['tipe_dominan'] as String?)?.trim();
        if (tipe != null && tipe.isNotEmpty) {
          result = result.copyWith(discCode: tipe);
        }
      }
    } catch (_) {}

    // 5. Rekomendasi karir -> kandidat teratas (list sudah terurut
    //    descending oleh RekomendasiKarirEngine sebelum disimpan).
    try {
      final doc =
          await _firestore.collection('rekomendasi_karir').doc(uid).get();
      if (doc.exists) {
        final list =
            List<Map<String, dynamic>>.from(doc.data()?['rekomendasi'] ?? []);
        if (list.isNotEmpty) {
          final top = list.first;
          final skorAkhir = (top['skor_akhir'] as num?)?.toDouble();
          final persenSiap =
              (top['persen_kesiapan_akademik'] as num?)?.toDouble();
          result = result.copyWith(
            matchScore: skorAkhir ?? result.matchScore,
            kesiapanAkademik: persenSiap ?? result.kesiapanAkademik,
          );
        }
      }
    } catch (_) {}

    return result;
  }

  /// @deprecated Tidak lagi dipakai. Progres roadmap sekarang dibaca
  /// LANGSUNG dari RoadmapRepository (lihat getResultByUid()), bukan dari
  /// collection 'test_results' lagi. Method ini dipertahankan hanya untuk
  /// kompatibilitas mundur kalau ada kode lama yang masih memanggilnya --
  /// aman dihapus setelah dipastikan tidak ada pemanggil lain.
  Future<void> saveRoadmapProgress(
    String uid, {
    required int completed,
    required int total,
  }) async {
    await _firestore.collection(_legacyCollection).doc(uid).set({
      'roadmapCompleted': completed,
      'roadmapTotal': total,
    }, SetOptions(merge: true));
  }
}
