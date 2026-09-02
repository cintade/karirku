import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/data/repositories/test/riasec_repository.dart';
import 'package:karirku/data/models/test/soal_riasec_model.dart';
import 'package:karirku/core/utils/riasec_calculator.dart';
import 'package:karirku/data/models/test/jawaban_riasec_model.dart';
import 'riasec_event.dart';
import 'riasec_state.dart';
import 'package:karirku/data/repositories/test/hasil_riasec_repository.dart';

class RiasecBloc extends Bloc<RiasecEvent, RiasecState> {
  final RiasecRepository repository;

  RiasecBloc({required this.repository}) : super(RiasecInitial()) {
    on<LoadSoalRiasecEvent>(_onLoadSoal);
    on<AnswerPairedComparisonEvent>(_onAnswerPaired);
    on<AnswerLikertEvent>(_onAnswerLikert);
    on<NextQuestionEvent>(_onNextQuestion);
    on<PreviousQuestionEvent>(_onPreviousQuestion);
    on<SubmitRiasecEvent>(_onSubmit);
  }

  // ============================================================
  // LOAD SOAL dari Firebase
  // ============================================================
  Future<void> _onLoadSoal(
      LoadSoalRiasecEvent event, Emitter<RiasecState> emit) async {
    emit(RiasecLoading());
    try {
      final soalMap = await repository.getAllSoalRiasec();
      emit(RiasecLoaded(
        soalPaired: soalMap['paired'] ?? [],
        soalLikert: soalMap['likert'] ?? [],
      ));
    } catch (e) {
      emit(RiasecError(message: e.toString()));
    }
  }

  // ============================================================
  // JAWAB Paired Comparison
  // Simpan chosen_riasec DAN not_chosen_riasec.
  // not_chosen_riasec tetap disimpan karena RiasecCalculator.hitungSkorPaired
  // butuh kedua dimensi untuk menambahkan +0 pada dimensi yang kalah (dimensi
  // yang menang → +5). Catatan: versi RiasecCalculator saat ini tidak lagi
  // menghitung/menyimpan jumlah berapa kali tiap dimensi ikut dibandingkan
  // (statistik itu sudah dihapus karena tidak memengaruhi skor akhir), tapi
  // not_chosen_riasec tetap wajib dikirim supaya dimensi yang kalah tercatat
  // dengan benar (+0, bukan tidak tercatat sama sekali).
  // ============================================================
  void _onAnswerPaired(
      AnswerPairedComparisonEvent event, Emitter<RiasecState> emit) {
    if (state is! RiasecLoaded) return;
    final current = state as RiasecLoaded;

    // Cari soal untuk tahu dimensi lawan (not_chosen)
    final soal = current.soalPaired.firstWhere(
      (s) => s.id == event.soalId,
      orElse: () => current.soalPaired.first,
    );

    // Tentukan dimensi yang tidak dipilih
    final notChosenRiasec = event.pilihanIndex == 0
        ? soal.pilihanB?.tipeRiasec // pilih A → lawan adalah B
        : soal.pilihanA?.tipeRiasec; // pilih B → lawan adalah A

    final newJawaban = Map<String, dynamic>.from(current.jawaban);
    newJawaban[event.soalId] = {
      'tipe_metode': 'paired_comparison',
      'chosen_riasec': event.chosenRiasecType,
      'not_chosen_riasec': notChosenRiasec ?? '',
      'pilihan_index': event.pilihanIndex,
    };

    emit(current.copyWith(jawaban: newJawaban));
  }

  // ============================================================
  // JAWAB Likert Scale
  // ============================================================
  void _onAnswerLikert(AnswerLikertEvent event, Emitter<RiasecState> emit) {
    if (state is! RiasecLoaded) return;
    final current = state as RiasecLoaded;

    final newJawaban = Map<String, dynamic>.from(current.jawaban);
    newJawaban[event.soalId] = {
      'tipe_metode': 'likert',
      'tipe_riasec': event.tipeRiasec,
      'skor': event.skor,
    };

    emit(current.copyWith(jawaban: newJawaban));
  }

  // ============================================================
  // NAVIGASI: Next Question
  // ============================================================
  void _onNextQuestion(NextQuestionEvent event, Emitter<RiasecState> emit) {
    if (state is! RiasecLoaded) return;
    final current = state as RiasecLoaded;

    if (!current.isLikertSection) {
      if (current.currentIndex < current.soalPaired.length - 1) {
        emit(current.copyWith(currentIndex: current.currentIndex + 1));
      } else {
        emit(current.copyWith(isLikertSection: true, currentIndex: 0));
      }
    } else {
      if (current.currentIndex < current.soalLikert.length - 1) {
        emit(current.copyWith(currentIndex: current.currentIndex + 1));
      }
    }
  }

  // ============================================================
  // NAVIGASI: Previous Question
  // ============================================================
  void _onPreviousQuestion(
      PreviousQuestionEvent event, Emitter<RiasecState> emit) {
    if (state is! RiasecLoaded) return;
    final current = state as RiasecLoaded;

    if (!current.isLikertSection) {
      if (current.currentIndex > 0) {
        emit(current.copyWith(currentIndex: current.currentIndex - 1));
      }
    } else {
      if (current.currentIndex > 0) {
        emit(current.copyWith(currentIndex: current.currentIndex - 1));
      } else {
        emit(current.copyWith(
          isLikertSection: false,
          currentIndex: current.soalPaired.length - 1,
        ));
      }
    }
  }

  // ============================================================
  // SUBMIT semua jawaban ke Firebase
  // ============================================================
  Future<void> _onSubmit(
      SubmitRiasecEvent event, Emitter<RiasecState> emit) async {
    if (state is! RiasecLoaded) return;
    final current = state as RiasecLoaded;

    emit(current.copyWith(isSubmitting: true));

    try {
      // ── 1. Konversi jawaban ke List<JawabanRiasecModel> ──────────────────
      final List<JawabanRiasecModel> jawabanList = [];
      current.jawaban.forEach((soalId, jawabanData) {
        jawabanList.add(JawabanRiasecModel(
          jawabanId: 'JWB_${DateTime.now().millisecondsSinceEpoch}_$soalId',
          soalId: soalId,
          mahasiswaId: event.mahasiswaId,
          pilihanSkor: jawabanData['skor'] ?? jawabanData['pilihan_index'] ?? 0,
          chosenRiasec: jawabanData['chosen_riasec'],
          tipeMetode: jawabanData['tipe_metode'] ?? '',
          tanggalPengerjaan: DateTime.now(),
        ));
      });

      // ── 2. Simpan jawaban mentah ke Firebase ─────────────────────────────
      await repository.submitJawabanRiasec(
        mahasiswaId: event.mahasiswaId,
        jawaban: jawabanList,
      );

      // ── 3. Siapkan data untuk perhitungan ────────────────────────────────
      // Paired: sertakan chosen_riasec + not_chosen_riasec
      final pairedAnswers = current.jawaban.entries
          .where((e) => e.value['tipe_metode'] == 'paired_comparison')
          .map((e) => {
                'chosen_riasec': e.value['chosen_riasec'] as String? ?? '',
                'not_chosen_riasec':
                    e.value['not_chosen_riasec'] as String? ?? '',
              })
          .toList();

      // Likert: tipe_riasec + skor
      final likertAnswers = current.jawaban.entries
          .where((e) => e.value['tipe_metode'] == 'likert')
          .map((e) => {
                'tipe_riasec': e.value['tipe_riasec'] as String? ?? '',
                'skor': e.value['skor'] as int? ?? 0,
              })
          .toList();

      // ── 4. Hitung skor dengan RiasecCalculator ───────────────────────────
      //   Paired  : skorPaired_d = jumlahMenang_d × 5 (kalah = +0)
      //   Likert  : totalLikert_d = jumlah semua skor Likert (1-5) per
      //             dimensi (TIDAK dirata-rata)
      //   Gabungan: skorAkhir_d = (skorPaired_d + totalLikert_d) / 2
      //
      // Catatan: hitungSkorPaired() dan hitungSkorLikert() sekarang langsung
      // mengembalikan Map<String, int> per dimensi (bukan lagi objek
      // PairedRaw/LikertRaw dengan field .skor/.totalSkor), karena
      // statistik tambahan (jumlahBanding, jumlahSoal) sudah dihapus dari
      // RiasecCalculator sebab tidak pernah dipakai di hitungSkorGabungan().
      final skorPaired = RiasecCalculator.hitungSkorPaired(pairedAnswers);
      final totalLikert = RiasecCalculator.hitungSkorLikert(likertAnswers);

      final skorGabunganDouble = RiasecCalculator.hitungSkorGabungan(
        skorPaired: skorPaired,
        totalLikert: totalLikert,
      );

      // PENTING: skorGabunganDouble masih skor MENTAH -- persis kolom
      // "Skor Akhir (mentah)" di Tabel 2 Excel, BUKAN kolom "Aktual %"
      // yang ditampilkan ke pengguna di sana. Sebelum ditampilkan, skor
      // mentah ini harus dinormalisasi dulu ke skala 0-100 relatif terhadap
      // dimensi tertinggi orang itu sendiri -- sama seperti normalizeScores()
      // di Excel (Skor Akhir_d / MAX(Skor Akhir semua dimensi) x 100).
      // Tanpa langkah ini, yang tampil di layar adalah angka mentah
      // (mis. 25, 18, 15, 13, 10, 8), bukan persentase (100, 72, 60, ...).
      final skorNormalisasi =
          RiasecCalculator.normalizeScores(skorGabunganDouble);

      // Dibulatkan ke int supaya kompatibel dengan tipe data yang sudah
      // dipakai di RiasecSubmitted (Map<String,int>).
      final skorGabungan =
          skorNormalisasi.map((k, v) => MapEntry(k, v.round()));

      // ── 5. Simpan hasil ke Firestore ─────────────────────────────────────
      // Yang disimpan: skor Paired mentah (menang × 5) dan skor Likert
      // total per dimensi (bukan lagi rata-rata), sebagai dasar audit/
      // tampilan rincian di halaman hasil.
      final hasilRepo = HasilRiasecRepository();
      await hasilRepo.simpanHasil(
        mahasiswaId: event.mahasiswaId,
        skorPc: skorPaired,
        skorLikert: totalLikert,
      );

      // ── 6. Emit hasil dengan skor gabungan ───────────────────────────────
      emit(RiasecSubmitted(hasilSkor: skorGabungan));
    } catch (e) {
      emit(RiasecError(message: 'Gagal menyimpan jawaban: $e'));
    }
  }
}
