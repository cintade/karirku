import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/models/mapping/mata_kuliah_model.dart';
import 'package:karirku/data/models/mapping/karir_model.dart';
import 'package:karirku/data/models/mapping/mapping_result_models.dart';

/// Service untuk fitur Mapping mobile — SKEMA SAMA dengan admin web:
/// collection "mata_kuliah" dan "karir" (relasi via array mk_pendukung,
/// TIDAK ADA collection "makukar").
class MappingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String collMataKuliah = 'mata_kuliah';
  static const String collKarir = 'karir';

  Future<List<MataKuliah>> getAllMataKuliah() async {
    final snap =
        await _db.collection(collMataKuliah).orderBy('mk_semester').get();
    return snap.docs.map((d) => MataKuliah.fromFirestore(d)).toList();
  }

  Future<List<Karir>> getAllKarir() async {
    final snap = await _db.collection(collKarir).orderBy('nama').get();
    return snap.docs.map((d) => Karir.fromFirestore(d)).toList();
  }

  Future<MataKuliah?> getMataKuliahByNama(String nama) async {
    final snap = await _db
        .collection(collMataKuliah)
        .where('mk_nama', isEqualTo: nama)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return MataKuliah.fromFirestore(snap.docs.first);
  }

  Future<int> getTotalMataKuliah() async {
    final snap = await _db.collection(collMataKuliah).count().get();
    return snap.count ?? 0;
  }

  Future<int> getTotalKarir() async {
    final snap = await _db.collection(collKarir).count().get();
    return snap.count ?? 0;
  }

  // ---------------------------------------------------------------------
  // Alur "MK -> Karir": hitung kecocokan tiap karir terhadap MK yang
  // sudah dipilih user, berbasis pita prioritas TINGGI (lihat
  // splitMkPendukungBands di karir_model.dart).
  // ---------------------------------------------------------------------
  Future<List<KarirMatchResult>> hitungRekomendasiProfesi(
    List<String> mkNamaDipilih,
  ) async {
    final semuaKarir = await getAllKarir();
    final hasil = <KarirMatchResult>[];

    for (final karir in semuaKarir) {
      final bands = splitMkPendukungBands(karir.mkPendukung);
      final matchedTinggi = bands.tinggi.where(mkNamaDipilih.contains).length;
      final matchedOverall =
          karir.mkPendukung.where(mkNamaDipilih.contains).length;

      if (matchedOverall == 0)
        continue; // skip karir yang sama sekali tidak relevan

      hasil.add(KarirMatchResult(
        karir: karir,
        matchedTinggi: matchedTinggi,
        totalTinggi: bands.tinggi.length,
        matchedOverall: matchedOverall,
        totalOverall: karir.mkPendukung.length,
      ));
    }

    hasil.sort((a, b) {
      final byTinggi = b.percent.compareTo(a.percent);
      if (byTinggi != 0) return byTinggi;
      return b.matchedOverall.compareTo(a.matchedOverall);
    });

    return hasil;
  }

  // ---------------------------------------------------------------------
  // Alur "Karir -> MK": detail lengkap kesiapan menuju satu karir,
  // dipecah per pita prioritas, dengan status selesai/belum berdasarkan
  // [mkSudahDiambil] (nama-nama MK yang sudah ditandai user).
  // ---------------------------------------------------------------------
  Future<KesiapanDetail> getKesiapanDetail(
    Karir karir,
    List<String> mkSudahDiambil,
  ) async {
    final bands = splitMkPendukungBands(karir.mkPendukung);

    Future<List<MkPendukungItem>> resolve(
        List<String> namaList, String band) async {
      final items = <MkPendukungItem>[];
      for (final nama in namaList) {
        final mk = await getMataKuliahByNama(nama);
        items.add(MkPendukungItem(
          nama: nama,
          mataKuliah: mk,
          band: band,
          selesai: mkSudahDiambil.contains(nama),
        ));
      }
      return items;
    }

    final tinggiItems = await resolve(bands.tinggi, 'tinggi');
    final sedangItems = await resolve(bands.sedang, 'sedang');
    final opsionalItems = await resolve(bands.opsional, 'opsional');

    final wajib = [...tinggiItems, ...sedangItems];
    final matchedWajib = wajib.where((i) => i.selesai).length;
    final opsionalBelum = opsionalItems.where((i) => !i.selesai).length;

    return KesiapanDetail(
      tinggi: tinggiItems,
      sedang: sedangItems,
      opsional: opsionalItems,
      matchedWajib: matchedWajib,
      totalWajib: wajib.length,
      opsionalBelum: opsionalBelum,
    );
  }
}
