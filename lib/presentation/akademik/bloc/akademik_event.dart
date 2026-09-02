// ============================================================
// AKADEMIK EVENT
// ============================================================
// Perubahan dari versi sebelumnya:
// UpdateNilaiEvent sekarang membawa NilaiHuruf enum langsung,
// bukan (nilaiHuruf: String, nilaiBobot: double) terpisah.
// Alasannya: nilaiTengah dan nilaiNormalisasi sudah otomatis
// terhitung dari enum, tidak perlu dikirim manual dari UI.
// ============================================================

import 'package:equatable/equatable.dart';
import 'package:karirku/data/models/akademik/mata_kuliah_model.dart';
import 'package:karirku/data/models/akademik/Sertifikasi_model.dart';

abstract class AkademikEvent extends Equatable {
  const AkademikEvent();
  @override
  List<Object?> get props => [];
}

/// Load data saat halaman pertama dibuka
class LoadAkademikEvent extends AkademikEvent {
  final String mahasiswaId;
  const LoadAkademikEvent({required this.mahasiswaId});
  @override
  List<Object?> get props => [mahasiswaId];
}

/// User mengetik di search box untuk cari mata kuliah
class SearchMataKuliahEvent extends AkademikEvent {
  final String keyword;
  const SearchMataKuliahEvent({required this.keyword});
  @override
  List<Object?> get props => [keyword];
}

/// User memilih mata kuliah dari hasil pencarian
class TambahMataKuliahEvent extends AkademikEvent {
  final MataKuliahModel mataKuliah;
  const TambahMataKuliahEvent({required this.mataKuliah});
  @override
  List<Object?> get props => [mataKuliah.id];
}

/// User memilih nilai untuk MK tertentu
/// Membawa NilaiHuruf enum — nilaiTengah & nilaiNormalisasi
/// otomatis terhitung dari enum (tidak perlu dikirim manual)
class UpdateNilaiEvent extends AkademikEvent {
  final String mataKuliahId;
  final NilaiHuruf nilai; // ← enum, bukan String + double terpisah

  const UpdateNilaiEvent({
    required this.mataKuliahId,
    required this.nilai,
  });

  @override
  List<Object?> get props => [mataKuliahId, nilai];
}

/// User mengisi/mengubah status sertifikasi untuk 1 skema.
/// BARU — bersifat opsional, tidak ikut validasi wajib-isi seperti MK.
class UpdateSertifikasiEvent extends AkademikEvent {
  final SkemaSertifikasi skema;
  final StatusSertifikasi status;
  final DateTime? tanggalUji;
  final String? noSertifikat;
  // BARU: hanya diisi kalau skema == SkemaSertifikasi.lainnya
  final String? namaSkemaLainnya;

  const UpdateSertifikasiEvent({
    required this.skema,
    required this.status,
    this.tanggalUji,
    this.noSertifikat,
    this.namaSkemaLainnya,
  });

  @override
  List<Object?> get props =>
      [skema, status, tanggalUji, noSertifikat, namaSkemaLainnya];
}

/// User menghapus/reset entri sertifikasi kembali ke "belum diisi"
class HapusSertifikasiEvent extends AkademikEvent {
  final SkemaSertifikasi skema;
  const HapusSertifikasiEvent({required this.skema});
  @override
  List<Object?> get props => [skema];
}

/// BARU: User mengisi/mengubah data TOEFL (opsional, tunggal per mahasiswa)
class UpdateToeflEvent extends AkademikEvent {
  final int skor;
  final JenisTesToefl? jenisTes;
  final DateTime? tanggalTes;

  const UpdateToeflEvent({
    required this.skor,
    this.jenisTes,
    this.tanggalTes,
  });

  @override
  List<Object?> get props => [skor, jenisTes, tanggalTes];
}

/// BARU: User menghapus/reset data TOEFL
class HapusToeflEvent extends AkademikEvent {
  const HapusToeflEvent();
}

/// User menghapus mata kuliah dari daftar
class HapusMataKuliahEvent extends AkademikEvent {
  final String mataKuliahId;
  const HapusMataKuliahEvent({required this.mataKuliahId});
  @override
  List<Object?> get props => [mataKuliahId];
}

/// User menekan "Selesai & Simpan" — submit ke Firebase
class SubmitDataAkademikEvent extends AkademikEvent {
  final String mahasiswaId;
  const SubmitDataAkademikEvent({required this.mahasiswaId});
  @override
  List<Object?> get props => [mahasiswaId];
}

/// Retry setelah error load
class RetryAkademikEvent extends AkademikEvent {
  final String mahasiswaId;
  const RetryAkademikEvent({required this.mahasiswaId});
  @override
  List<Object?> get props => [mahasiswaId];
}