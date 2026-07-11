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

  const AkademikLoaded({
    required this.katalogMataKuliah,
    this.hasilPencarian = const [],
    this.keyword = '',
    this.mataKuliahDiambil = const [],
    this.isSubmitting = false,
    this.errorValidasi,
  });

  AkademikLoaded copyWith({
    List<MataKuliahModel>? katalogMataKuliah,
    List<MataKuliahModel>? hasilPencarian,
    String? keyword,
    List<MataKuliahDiambilModel>? mataKuliahDiambil,
    bool? isSubmitting,
    String? errorValidasi,
    bool clearError = false,
  }) {
    return AkademikLoaded(
      katalogMataKuliah: katalogMataKuliah ?? this.katalogMataKuliah,
      hasilPencarian: hasilPencarian ?? this.hasilPencarian,
      keyword: keyword ?? this.keyword,
      mataKuliahDiambil: mataKuliahDiambil ?? this.mataKuliahDiambil,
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

  const AkademikSubmitSuccess({
    required this.jumlahMK,
    required this.totalSKS,
    required this.daftarMK,
  });

  @override
  List<Object?> get props => [jumlahMK, totalSKS];
}
