// ============================================================
// AKADEMIK STATE
// ============================================================
// Perubahan dari versi sebelumnya:
// 1. DIHAPUS: ipkSementara — UI akademik tidak tampilkan IPK
// 2. DIHAPUS: bobotTotal — diganti nilaiNormalisasi untuk SAW
// 3. DITAMBAH: jumlahMKDenganNilai (untuk info di UI)
// 4. AkademikSubmitSuccess tidak lagi membawa ipk — hanya
//    jumlah MK dan totalSKS sebagai ringkasan
// ============================================================

import 'package:equatable/equatable.dart';
import 'package:karirku/data/models/akademik/mata_kuliah_model.dart';
import 'package:karirku/data/models/akademik/Sertifikasi_model.dart';

abstract class AkademikState extends Equatable {
  const AkademikState();
  @override
  List<Object?> get props => [];
}

class AkademikInitial extends AkademikState {}

class AkademikLoading extends AkademikState {}

class AkademikLoaded extends AkademikState {
  /// Katalog semua MK dari Firebase (diinput admin)
  final List<MataKuliahModel> katalogMataKuliah;

  /// Hasil filter pencarian dari katalog
  final List<MataKuliahModel> hasilPencarian;

  /// Kata kunci pencarian saat ini
  final String keyword;

  /// Daftar MK yang sudah dipilih user + nilainya
  final List<MataKuliahDiambilModel> mataKuliahDiambil;

  /// BARU: sertifikasi yang sudah diisi user (OPSIONAL — boleh kosong,
  /// hanya berisi skema yang sudah disentuh user, bukan 5 entry default)
  final List<SertifikasiDiambilModel> sertifikasiDiambil;

  /// BARU: data TOEFL (OPSIONAL, tunggal). Null = belum diisi.
  final ToeflDataModel? toeflData;

  /// Sedang dalam proses menyimpan ke Firebase
  final bool isSubmitting;

  /// Pesan error validasi (tidak null = ada error)
  final String? errorValidasi;

  // ── Computed properties ──

  /// Total SKS yang diambil
  int get totalSKS => mataKuliahDiambil.fold(0, (sum, mk) => sum + mk.sks);

  /// Jumlah MK yang sudah diisi nilainya
  int get jumlahMKDenganNilai =>
      mataKuliahDiambil.where((mk) => mk.nilaiHuruf.isNotEmpty).length;

  /// Apakah semua MK sudah diisi nilainya
  bool get semuaSudahDiNilai =>
      mataKuliahDiambil.isNotEmpty &&
      mataKuliahDiambil.every((mk) => mk.nilaiHuruf.isNotEmpty);

  /// ID MK yang sudah dipilih (untuk disable di hasil pencarian)
  Set<String> get idMKDipilih =>
      mataKuliahDiambil.map((mk) => mk.mataKuliahId).toSet();

  /// BARU: cari entri sertifikasi untuk 1 skema (null = belum diisi user)
  SertifikasiDiambilModel? sertifikasiUntuk(SkemaSertifikasi skema) {
    for (final s in sertifikasiDiambil) {
      if (s.skema == skema) return s;
    }
    return null;
  }

  /// BARU: jumlah skema yang sudah dinyatakan Lulus (untuk info di header)
  int get jumlahSertifikasiLulus =>
      sertifikasiDiambil.where((s) => s.sudahLulus).length;

  const AkademikLoaded({
    required this.katalogMataKuliah,
    this.hasilPencarian = const [],
    this.keyword = '',
    this.mataKuliahDiambil = const [],
    this.sertifikasiDiambil = const [],
    this.toeflData,
    this.isSubmitting = false,
    this.errorValidasi,
  });

  AkademikLoaded copyWith({
    List<MataKuliahModel>? katalogMataKuliah,
    List<MataKuliahModel>? hasilPencarian,
    String? keyword,
    List<MataKuliahDiambilModel>? mataKuliahDiambil,
    List<SertifikasiDiambilModel>? sertifikasiDiambil,
    ToeflDataModel? toeflData,
    bool clearToefl = false,
    bool? isSubmitting,
    String? errorValidasi,
    bool clearError = false,
  }) {
    return AkademikLoaded(
      katalogMataKuliah: katalogMataKuliah ?? this.katalogMataKuliah,
      hasilPencarian: hasilPencarian ?? this.hasilPencarian,
      keyword: keyword ?? this.keyword,
      mataKuliahDiambil: mataKuliahDiambil ?? this.mataKuliahDiambil,
      sertifikasiDiambil: sertifikasiDiambil ?? this.sertifikasiDiambil,
      toeflData: clearToefl ? null : (toeflData ?? this.toeflData),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorValidasi: clearError ? null : (errorValidasi ?? this.errorValidasi),
    );
  }

  @override
  List<Object?> get props => [
        katalogMataKuliah,
        hasilPencarian,
        keyword,
        mataKuliahDiambil,
        sertifikasiDiambil,
        toeflData,
        isSubmitting,
        errorValidasi,
      ];
}

class AkademikError extends AkademikState {
  final String message;
  const AkademikError({required this.message});
  @override
  List<Object?> get props => [message];
}

/// Data berhasil disimpan ke Firebase
class AkademikSubmitSuccess extends AkademikState {
  final int jumlahMK;
  final int totalSKS;
  final List<MataKuliahDiambilModel> daftarMK;
  final int jumlahSertifikasiLulus; // BARU — default 0, tidak wajib ada

  const AkademikSubmitSuccess({
    required this.jumlahMK,
    required this.totalSKS,
    required this.daftarMK,
    this.jumlahSertifikasiLulus = 0,
  });

  @override
  List<Object?> get props => [jumlahMK, totalSKS, jumlahSertifikasiLulus];
}