// ============================================================
// AKADEMIK BLOC
// ============================================================
// Perubahan dari versi sebelumnya:
//
// _onTambah: MataKuliahDiambilModel.dariPilihan() (factory baru)
// _onUpdateNilai: menerima NilaiHuruf enum, set nilaiTengah +
//   nilaiNormalisasi otomatis dari enum (tidak perlu hitung manual)
// _onSubmit: tidak lagi hitung IPK — simpan nilaiNormalisasi per MK
//   dan emit AkademikSubmitSuccess tanpa field ipk
// ============================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/data/models/akademik/mata_kuliah_model.dart';
import 'package:karirku/data/models/akademik/Sertifikasi_model.dart';
import 'package:karirku/data/repositories/akademik/akademik_repository.dart';
import 'akademik_event.dart';
import 'akademik_state.dart';

class AkademikBloc extends Bloc<AkademikEvent, AkademikState> {
  final AkademikRepository repository;

  AkademikBloc({required this.repository}) : super(AkademikInitial()) {
    on<LoadAkademikEvent>(_onLoad);
    on<SearchMataKuliahEvent>(_onSearch);
    on<TambahMataKuliahEvent>(_onTambah);
    on<UpdateNilaiEvent>(_onUpdateNilai);
    on<HapusMataKuliahEvent>(_onHapus);
    on<UpdateSertifikasiEvent>(_onUpdateSertifikasi); // BARU
    on<HapusSertifikasiEvent>(_onHapusSertifikasi); // BARU
    on<UpdateToeflEvent>(_onUpdateToefl); // BARU
    on<HapusToeflEvent>(_onHapusToefl); // BARU
    on<SubmitDataAkademikEvent>(_onSubmit);
    on<RetryAkademikEvent>(_onRetry);
  }

  // ─────────────────────────────────────────────
  // LOAD
  // ─────────────────────────────────────────────
  Future<void> _onLoad(
      LoadAkademikEvent event, Emitter<AkademikState> emit) async {
    emit(AkademikLoading());
    try {
      final results = await Future.wait([
        repository.getKatalogMataKuliah(),
        repository.getMataKuliahDiambil(event.mahasiswaId),
        repository.getSertifikasiDiambil(event.mahasiswaId), // BARU
        repository.getToefl(event.mahasiswaId), // BARU
      ]);

      final katalog = results[0] as List<MataKuliahModel>;
      final diambil = results[1] as List<MataKuliahDiambilModel>;
      final sertifikasi = results[2] as List<SertifikasiDiambilModel>;
      final toefl = results[3] as ToeflDataModel?;

      if (katalog.isEmpty) {
        emit(const AkademikError(
            message: 'Daftar mata kuliah belum tersedia. '
                'Hubungi administrator.'));
        return;
      }

      emit(AkademikLoaded(
        katalogMataKuliah: katalog,
        mataKuliahDiambil: diambil,
        sertifikasiDiambil: sertifikasi,
        toeflData: toefl,
      ));
    } catch (e) {
      emit(AkademikError(message: e.toString()));
    }
  }

  // ─────────────────────────────────────────────
  // SEARCH
  // ─────────────────────────────────────────────
  void _onSearch(SearchMataKuliahEvent event, Emitter<AkademikState> emit) {
    if (state is! AkademikLoaded) return;
    final current = state as AkademikLoaded;

    final lower = event.keyword.toLowerCase().trim();
    final hasil = lower.isEmpty
        ? <MataKuliahModel>[]
        : current.katalogMataKuliah
            .where((mk) =>
                !current.idMKDipilih.contains(mk.id) &&
                (mk.nama.toLowerCase().contains(lower) ||
                    mk.kode.toLowerCase().contains(lower)))
            .toList();

    emit(current.copyWith(
      keyword: event.keyword,
      hasilPencarian: hasil,
      clearError: true,
    ));
  }

  // ─────────────────────────────────────────────
  // TAMBAH: User memilih MK dari hasil pencarian
  // Buat model dengan nilai kosong dulu (user belum pilih nilai)
  // ─────────────────────────────────────────────
  void _onTambah(TambahMataKuliahEvent event, Emitter<AkademikState> emit) {
    if (state is! AkademikLoaded) return;
    final current = state as AkademikLoaded;
    final mk = event.mataKuliah;

    if (current.idMKDipilih.contains(mk.id)) return; // cegah duplikat

    // Buat model baru dengan nilai kosong — user belum pilih nilai
    // nilaiHuruf: '' berarti belum diisi → tombol submit disabled
    final baru = MataKuliahDiambilModel(
      mahasiswaId: '', // diisi saat submit
      mataKuliahId: mk.id,
      kodeMataKuliah: mk.kode,
      namaMataKuliah: mk.nama,
      sks: mk.sks,
      nilaiHuruf: '', // belum dipilih
      nilaiTengah: 0.0, // akan diupdate saat user pilih nilai
      nilaiNormalisasi: 0.0, // akan diupdate saat user pilih nilai
      semester: '',
    );

    emit(current.copyWith(
      mataKuliahDiambil: [...current.mataKuliahDiambil, baru],
      keyword: '',
      hasilPencarian: [],
      clearError: true,
    ));
  }

  // ─────────────────────────────────────────────
  // UPDATE NILAI: User memilih nilai dari bottom sheet
  //
  // Perbedaan dari versi lama:
  // Dulu: menerima (nilaiHuruf: String, nilaiBobot: double)
  // Sekarang: menerima NilaiHuruf enum langsung
  //
  // Kenapa? Karena nilaiTengah dan nilaiNormalisasi sudah
  // terhitung otomatis dari enum — tidak perlu logic di UI
  //
  // Contoh untuk nilai A:
  //   nilai.label = 'A'
  //   nilai.nilaiTengah = 90.0   ← (80+100)/2
  //   nilai.nilaiNormalisasi = 0.90  ← 90/100, ini yg dipakai SAW
  // ─────────────────────────────────────────────
  void _onUpdateNilai(UpdateNilaiEvent event, Emitter<AkademikState> emit) {
    if (state is! AkademikLoaded) return;
    final current = state as AkademikLoaded;

    final updated = current.mataKuliahDiambil.map((mk) {
      if (mk.mataKuliahId == event.mataKuliahId) {
        return mk.copyWith(
          nilaiHuruf: event.nilai.label,
          nilaiTengah: event.nilai.nilaiTengah,
          nilaiNormalisasi: event.nilai.nilaiNormalisasi,
        );
      }
      return mk;
    }).toList();

    emit(current.copyWith(
      mataKuliahDiambil: updated,
      clearError: true,
    ));
  }

  // ─────────────────────────────────────────────
  // HAPUS
  // ─────────────────────────────────────────────
  void _onHapus(HapusMataKuliahEvent event, Emitter<AkademikState> emit) {
    if (state is! AkademikLoaded) return;
    final current = state as AkademikLoaded;

    final updated = current.mataKuliahDiambil
        .where((mk) => mk.mataKuliahId != event.mataKuliahId)
        .toList();

    emit(current.copyWith(
      mataKuliahDiambil: updated,
      clearError: true,
    ));
  }

  // ─────────────────────────────────────────────
  // UPDATE SERTIFIKASI (BARU — opsional, upsert per skema)
  // Karena document id di Firestore = skema.key, cukup replace/tambah
  // entri di list lokal dgn skema yang sama (bukan tambah duplikat).
  // ─────────────────────────────────────────────
  void _onUpdateSertifikasi(
      UpdateSertifikasiEvent event, Emitter<AkademikState> emit) {
    if (state is! AkademikLoaded) return;
    final current = state as AkademikLoaded;

    final baru = SertifikasiDiambilModel(
      mahasiswaId: '', // diisi saat submit, sama seperti pola MK
      skema: event.skema,
      status: event.status,
      tanggalUji: event.tanggalUji,
      noSertifikat: event.noSertifikat,
      namaSkemaLainnya: event.namaSkemaLainnya, // BARU
    );

    final tanpaSkemaIni = current.sertifikasiDiambil
        .where((s) => s.skema != event.skema)
        .toList();

    emit(current.copyWith(
      sertifikasiDiambil: [...tanpaSkemaIni, baru],
      clearError: true,
    ));
  }

  // ─────────────────────────────────────────────
  // HAPUS/RESET SERTIFIKASI (BARU)
  // ─────────────────────────────────────────────
  void _onHapusSertifikasi(
      HapusSertifikasiEvent event, Emitter<AkademikState> emit) {
    if (state is! AkademikLoaded) return;
    final current = state as AkademikLoaded;

    final updated = current.sertifikasiDiambil
        .where((s) => s.skema != event.skema)
        .toList();

    emit(current.copyWith(sertifikasiDiambil: updated, clearError: true));
  }

  // ─────────────────────────────────────────────
  // UPDATE / HAPUS TOEFL (BARU — opsional, data tunggal)
  // ─────────────────────────────────────────────
  void _onUpdateToefl(UpdateToeflEvent event, Emitter<AkademikState> emit) {
    if (state is! AkademikLoaded) return;
    final current = state as AkademikLoaded;

    emit(current.copyWith(
      toeflData: ToeflDataModel(
        skor: event.skor,
        jenisTes: event.jenisTes,
        tanggalTes: event.tanggalTes,
      ),
      clearError: true,
    ));
  }

  void _onHapusToefl(HapusToeflEvent event, Emitter<AkademikState> emit) {
    if (state is! AkademikLoaded) return;
    final current = state as AkademikLoaded;
    emit(current.copyWith(clearToefl: true, clearError: true));
  }

  // ─────────────────────────────────────────────
  // SUBMIT: Validasi → Simpan ke Firebase
  //
  // Perbedaan dari versi lama:
  // - Tidak menghitung IPK
  // - AkademikSubmitSuccess membawa jumlahMK bukan ipk
  // - Setiap MK sudah membawa nilaiNormalisasi yang akan
  //   dipakai langsung oleh mesin SAW saat rekomendasi
  // ─────────────────────────────────────────────
  Future<void> _onSubmit(
      SubmitDataAkademikEvent event, Emitter<AkademikState> emit) async {
    if (state is! AkademikLoaded) return;
    final current = state as AkademikLoaded;

    // ── Validasi 1: minimal ada 1 MK ──
    if (current.mataKuliahDiambil.isEmpty) {
      emit(current.copyWith(
          errorValidasi: 'Tambahkan minimal satu mata kuliah terlebih dahulu'));
      return;
    }

    // ── Validasi 2: semua nilai harus terisi ──
    final belumDiNilai = current.mataKuliahDiambil
        .where((mk) => mk.nilaiHuruf.isEmpty)
        .map((mk) => mk.namaMataKuliah)
        .toList();
    if (belumDiNilai.isNotEmpty) {
      emit(current.copyWith(
          errorValidasi:
              'Nilai belum diisi untuk: ${belumDiNilai.join(', ')}'));
      return;
    }

    // ── Validasi 3: tidak ada duplikat ──
    final ids = current.mataKuliahDiambil.map((mk) => mk.mataKuliahId);
    if (ids.length != ids.toSet().length) {
      emit(current.copyWith(errorValidasi: 'Terdapat mata kuliah duplikat'));
      return;
    }

    emit(current.copyWith(isSubmitting: true, clearError: true));

    try {
      // Inject mahasiswaId ke semua item sebelum disimpan
      final daftarFinal = current.mataKuliahDiambil
          .map((mk) => MataKuliahDiambilModel(
                id: mk.id,
                mahasiswaId: event.mahasiswaId,
                mataKuliahId: mk.mataKuliahId,
                kodeMataKuliah: mk.kodeMataKuliah,
                namaMataKuliah: mk.namaMataKuliah,
                sks: mk.sks,
                nilaiHuruf: mk.nilaiHuruf,
                nilaiTengah: mk.nilaiTengah,
                nilaiNormalisasi: mk.nilaiNormalisasi, // ← SAW butuh ini
                semester: mk.semester,
              ))
          .toList();

      await repository.simpanDataAkademik(
        mahasiswaId: event.mahasiswaId,
        daftarMK: daftarFinal,
      );

      // BARU: simpan sertifikasi kalau ada yang diisi — TIDAK divalidasi
      // wajib, list boleh kosong dan itu sah-sah saja.
      for (final sert in current.sertifikasiDiambil) {
        await repository.simpanSertifikasi(
          mahasiswaId: event.mahasiswaId,
          sertifikasi: sert.copyWith(mahasiswaId: event.mahasiswaId),
        );
      }

      // BARU: simpan TOEFL kalau diisi — juga opsional, tidak divalidasi.
      if (current.toeflData != null) {
        await repository.simpanToefl(
          mahasiswaId: event.mahasiswaId,
          toefl: current.toeflData!,
        );
      }

      final totalSKS = daftarFinal.fold(0, (s, mk) => s + mk.sks);

      emit(AkademikSubmitSuccess(
        jumlahMK: daftarFinal.length,
        totalSKS: totalSKS,
        daftarMK: daftarFinal,
        jumlahSertifikasiLulus: current.jumlahSertifikasiLulus, // BARU
      ));
    } catch (e) {
      emit(current.copyWith(
        isSubmitting: false,
        errorValidasi: 'Gagal menyimpan: $e',
      ));
    }
  }

  // ─────────────────────────────────────────────
  // RETRY
  // ─────────────────────────────────────────────
  Future<void> _onRetry(
      RetryAkademikEvent event, Emitter<AkademikState> emit) async {
    add(LoadAkademikEvent(mahasiswaId: event.mahasiswaId));
  }
}