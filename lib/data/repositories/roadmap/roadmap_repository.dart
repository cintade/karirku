import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/roadmap/roadmap_model.dart';
import 'package:karirku/data/models/roadmap/roadmap_langkah_model.dart';

class RoadmapRepository {
  final _db = FirebaseFirestore.instance;

  CollectionReference get _colRoadmap => _db.collection('roadmap');
  CollectionReference get _colLangkah => _db.collection('roadmap_langkah');
  CollectionReference get _colLog => _db.collection('roadmap_log');
  CollectionReference get _colRekomendasi =>
      _db.collection('rekomendasi_karir');
  CollectionReference get _colRiwayatSkor =>
      _db.collection('riwayat_skor_akademik');

  // ─── Ambil roadmap aktif milik mahasiswa ────────────────────────────────────
  Future<RoadmapModel?> getRoadmapAktif(String mahasiswaId) async {
    final snap = await _colRoadmap
        .where('mahasiswa_id', isEqualTo: mahasiswaId)
        .where('status_roadmap', isEqualTo: 'aktif')
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return RoadmapModel.fromFirestore(snap.docs.first);
  }

  // ─── Stream roadmap aktif ───────────────────────────────────────────────────
  Stream<RoadmapModel?> streamRoadmapAktif(String mahasiswaId) {
    return _colRoadmap
        .where('mahasiswa_id', isEqualTo: mahasiswaId)
        .where('status_roadmap', isEqualTo: 'aktif')
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty
            ? null
            : RoadmapModel.fromFirestore(snap.docs.first));
  }

  // ─── Buat roadmap baru saat mahasiswa pilih karir ───────────────────────────
  Future<RoadmapModel> buatRoadmap({
    required String mahasiswaId,
    required String karierId,
  }) async {
    // Cek apakah sudah ada roadmap untuk karir ini
    final existing = await _colRoadmap
        .where('mahasiswa_id', isEqualTo: mahasiswaId)
        .where('karir_id', isEqualTo: karierId)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      return RoadmapModel.fromFirestore(existing.docs.first);
    }

    final roadmap = RoadmapModel(
      mahasiswaId: mahasiswaId,
      karierId: karierId,
      statusRoadmap: 'aktif',
      tanggalDibuat: DateTime.now(),
    );
    final ref = await _colRoadmap.add(roadmap.toFirestore());
    return roadmap.copyWith(docId: ref.id);
  }

  // ─── Ambil langkah master dari admin ────────────────────────────────────────
  Stream<List<RoadmapLangkah>> streamLangkahByKarir(String karierId) {
    return _colLangkah
        .where('karir_id', isEqualTo: karierId)
        .snapshots()
        .map((snap) {
      final list =
          snap.docs.map((d) => RoadmapLangkah.fromFirestore(d)).toList();
      list.sort((a, b) => a.urutan.compareTo(b.urutan));
      return list;
    });
  }

  // ─── Ambil status langkah mahasiswa dari roadmap_log ────────────────────────
  // key: langkahId, value: status terbaru
  Stream<Map<String, String>> streamStatusLangkah(String mahasiswaId) {
    return _colLog
        .where('mahasiswa_id', isEqualTo: mahasiswaId)
        .snapshots()
        .map((snap) {
      final Map<String, String> statusMap = {};
      // Ambil status terbaru per langkah
      final sorted = snap.docs.toList()
        ..sort((a, b) {
          final tA = (a.data() as Map)['tgl_update'] as Timestamp?;
          final tB = (b.data() as Map)['tgl_update'] as Timestamp?;
          return (tB?.millisecondsSinceEpoch ?? 0)
              .compareTo(tA?.millisecondsSinceEpoch ?? 0);
        });
      for (final doc in sorted) {
        final d = doc.data() as Map<String, dynamic>;
        final langkahId = d['langkah_id'] as String? ?? '';
        if (langkahId.isNotEmpty && !statusMap.containsKey(langkahId)) {
          statusMap[langkahId] = d['status_baru'] as String? ?? 'belum';
        }
      }
      return statusMap;
    });
  }

  // ─── Update status langkah + simpan log ─────────────────────────────────────
  Future<void> updateStatusLangkah({
    required String mahasiswaId,
    required String langkahId,
    required String statusBaru,
    String catatan = '',
  }) async {
    final log = RoadmapLog(
      mahasiswaId: mahasiswaId,
      langkahId: langkahId,
      statusBaru: statusBaru,
      catatan: catatan,
    );
    await _colLog.add(log.toFirestore());
  }

  // ─── Hitung progress (%) ─────────────────────────────────────────────────────
  double hitungProgress(
      List<RoadmapLangkah> langkahList, Map<String, String> statusMap) {
    if (langkahList.isEmpty) return 0;
    final selesai =
        langkahList.where((l) => statusMap[l.docId] == 'selesai').length;
    return selesai / langkahList.length;
  }

  // ─── Simpan % kesiapan akademik terbaru ke rekomendasi_karir ────────────────
  // Field ini yang dibaca HomeController untuk kartu "Karir Target Kamu" di
  // Beranda, jadi harus disinkronkan setiap kali progress roadmap berubah.
  Future<void> simpanPersenKesiapanAkademik({
    required String mahasiswaId,
    required double persenBaru,
  }) async {
    final docRef = _colRekomendasi.doc(mahasiswaId);
    final doc = await docRef.get();
    if (!doc.exists) return;

    final data = doc.data() as Map<String, dynamic>;
    final rekomendasi =
        List<Map<String, dynamic>>.from(data['rekomendasi'] ?? []);
    if (rekomendasi.isEmpty) return;

    // Kandidat pertama = karir yang sedang di-roadmap-kan (skor_akhir
    // tertinggi), sesuai konvensi yang sudah dipakai HomeController.
    rekomendasi[0] = {
      ...rekomendasi[0],
      'persen_kesiapan_akademik': persenBaru.round(),
    };

    await docRef.update({'rekomendasi': rekomendasi});
  }

  // ─── Rekam riwayat skor kesiapan akademik ───────────────────────────────────
  Future<void> catatRiwayatSkor({
    required String mahasiswaId,
    required double persen,
  }) async {
    await _colRiwayatSkor.add({
      'mahasiswa_id': mahasiswaId,
      'persen': persen.round(),
      'tgl': FieldValue.serverTimestamp(),
    });
  }

  // ─── Proses lengkap sesuai activity diagram ─────────────────────────────────
  // 1. Update status langkah -> simpan ke roadmap_log
  // 2. Hitung ulang % kesiapan akademik dari status terbaru
  // 3. Rekam riwayat skor
  // 4. Simpan % terbaru ke rekomendasi_karir (dibaca oleh Beranda)
  // Kalau salah satu langkah gagal, exception dilempar ke UI supaya bisa
  // ditampilkan tombol "coba lagi".
  Future<void> updateStatusDanHitungUlang({
    required String mahasiswaId,
    required String langkahId,
    required String statusBaru,
    required List<RoadmapLangkah> semuaLangkah,
    required Map<String, String> statusMapLama,
  }) async {
    await updateStatusLangkah(
      mahasiswaId: mahasiswaId,
      langkahId: langkahId,
      statusBaru: statusBaru,
    );

    final statusMapBaru = Map<String, String>.from(statusMapLama)
      ..[langkahId] = statusBaru;
    final persenBaru = hitungProgress(semuaLangkah, statusMapBaru) * 100;

    await catatRiwayatSkor(mahasiswaId: mahasiswaId, persen: persenBaru);
    await simpanPersenKesiapanAkademik(
      mahasiswaId: mahasiswaId,
      persenBaru: persenBaru,
    );
  }
}

// Extension copyWith untuk RoadmapModel
extension RoadmapModelX on RoadmapModel {
  RoadmapModel copyWith({
    String? docId,
    String? mahasiswaId,
    String? karierId,
    String? statusRoadmap,
    DateTime? tanggalDibuat,
    DateTime? tglTargetSelesai,
  }) =>
      RoadmapModel(
        docId: docId ?? this.docId,
        mahasiswaId: mahasiswaId ?? this.mahasiswaId,
        karierId: karierId ?? this.karierId,
        statusRoadmap: statusRoadmap ?? this.statusRoadmap,
        tanggalDibuat: tanggalDibuat ?? this.tanggalDibuat,
        tglTargetSelesai: tglTargetSelesai ?? this.tglTargetSelesai,
      );
}
