import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/data/models/test/disc_model.dart';
import 'package:karirku/data/repositories/test/disc_repository.dart';

// ══════════════════════════════════════════════════════════════
// EVENTS
// ══════════════════════════════════════════════════════════════
abstract class DiscEvent extends Equatable {
  const DiscEvent();
  @override
  List<Object?> get props => [];
}

class LoadDiscEvent extends DiscEvent {
  final String mahasiswaId;
  const LoadDiscEvent({required this.mahasiswaId});
  @override
  List<Object?> get props => [mahasiswaId];
}

// Pilih Most untuk soal tertentu
class PilihMostEvent extends DiscEvent {
  final String soalId;
  final String dimensi;
  const PilihMostEvent({required this.soalId, required this.dimensi});
  @override
  List<Object?> get props => [soalId, dimensi];
}

// Pilih Least untuk soal tertentu
class PilihLeastEvent extends DiscEvent {
  final String soalId;
  final String dimensi;
  const PilihLeastEvent({required this.soalId, required this.dimensi});
  @override
  List<Object?> get props => [soalId, dimensi];
}

class NextSoalDiscEvent extends DiscEvent {}

class PrevSoalDiscEvent extends DiscEvent {}

class SubmitDiscEvent extends DiscEvent {
  final String mahasiswaId;
  const SubmitDiscEvent({required this.mahasiswaId});
  @override
  List<Object?> get props => [mahasiswaId];
}

// ══════════════════════════════════════════════════════════════
// STATES
// ══════════════════════════════════════════════════════════════
abstract class DiscState extends Equatable {
  const DiscState();
  @override
  List<Object?> get props => [];
}

class DiscInitial extends DiscState {}

class DiscLoading extends DiscState {}

class DiscLoaded extends DiscState {
  final List<SoalDiscModel> soalList;
  final int currentIndex;
  final Map<String, JawabanDiscSoal> jawaban; // soalId -> JawabanDiscSoal
  final bool isSubmitting;

  const DiscLoaded({
    required this.soalList,
    required this.currentIndex,
    required this.jawaban,
    this.isSubmitting = false,
  });

  SoalDiscModel get currentSoal => soalList[currentIndex];
  int get totalSoal => soalList.length;
  bool get isFirst => currentIndex == 0;
  bool get isLast => currentIndex == soalList.length - 1;

  JawabanDiscSoal get jawabanSaat =>
      jawaban[currentSoal.docId] ?? const JawabanDiscSoal();

  // Soal ini sudah dijawab lengkap (both Most & Least)
  bool get soalSaatSudahDijawab => jawabanSaat.sudahLengkap;

  // Semua soal sudah dijawab lengkap
  bool get semuaDijawab =>
      soalList.every((s) => jawaban[s.docId]?.sudahLengkap == true);

  int get jumlahDijawab => jawaban.values.where((j) => j.sudahLengkap).length;

  DiscLoaded copyWith({
    int? currentIndex,
    Map<String, JawabanDiscSoal>? jawaban,
    bool? isSubmitting,
  }) {
    return DiscLoaded(
      soalList: soalList,
      currentIndex: currentIndex ?? this.currentIndex,
      jawaban: jawaban ?? this.jawaban,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [soalList, currentIndex, jawaban, isSubmitting];
}

class DiscError extends DiscState {
  final String message;
  const DiscError({required this.message});
  @override
  List<Object?> get props => [message];
}

class DiscSubmitSuccess extends DiscState {
  final HasilDiscModel hasil;
  const DiscSubmitSuccess({required this.hasil});
  @override
  List<Object?> get props => [hasil];
}

// ══════════════════════════════════════════════════════════════
// BLOC
// ══════════════════════════════════════════════════════════════
class DiscBloc extends Bloc<DiscEvent, DiscState> {
  final DiscRepository repository;

  DiscBloc({required this.repository}) : super(DiscInitial()) {
    on<LoadDiscEvent>(_onLoad);
    on<PilihMostEvent>(_onPilihMost);
    on<PilihLeastEvent>(_onPilihLeast);
    on<NextSoalDiscEvent>(_onNext);
    on<PrevSoalDiscEvent>(_onPrev);
    on<SubmitDiscEvent>(_onSubmit);
  }

  Future<void> _onLoad(LoadDiscEvent event, Emitter<DiscState> emit) async {
    emit(DiscLoading());
    try {
      final soalList = await repository.getSoal();
      emit(DiscLoaded(soalList: soalList, currentIndex: 0, jawaban: {}));
    } catch (e) {
      emit(DiscError(message: e.toString()));
    }
  }

  void _onPilihMost(PilihMostEvent event, Emitter<DiscState> emit) {
    if (state is! DiscLoaded) return;
    final s = state as DiscLoaded;
    final jwb = s.jawaban[event.soalId] ?? const JawabanDiscSoal();

    // Tidak boleh sama dengan Least yang sudah dipilih
    if (jwb.leastDimensi == event.dimensi) return;

    final updated = Map<String, JawabanDiscSoal>.from(s.jawaban)
      ..[event.soalId] = jwb.copyWith(mostDimensi: event.dimensi);
    emit(s.copyWith(jawaban: updated));
  }

  void _onPilihLeast(PilihLeastEvent event, Emitter<DiscState> emit) {
    if (state is! DiscLoaded) return;
    final s = state as DiscLoaded;
    final jwb = s.jawaban[event.soalId] ?? const JawabanDiscSoal();

    // Tidak boleh sama dengan Most yang sudah dipilih
    if (jwb.mostDimensi == event.dimensi) return;

    final updated = Map<String, JawabanDiscSoal>.from(s.jawaban)
      ..[event.soalId] = jwb.copyWith(leastDimensi: event.dimensi);
    emit(s.copyWith(jawaban: updated));
  }

  void _onNext(NextSoalDiscEvent event, Emitter<DiscState> emit) {
    if (state is! DiscLoaded) return;
    final s = state as DiscLoaded;
    if (!s.isLast) emit(s.copyWith(currentIndex: s.currentIndex + 1));
  }

  void _onPrev(PrevSoalDiscEvent event, Emitter<DiscState> emit) {
    if (state is! DiscLoaded) return;
    final s = state as DiscLoaded;
    if (!s.isFirst) emit(s.copyWith(currentIndex: s.currentIndex - 1));
  }

  Future<void> _onSubmit(SubmitDiscEvent event, Emitter<DiscState> emit) async {
    if (state is! DiscLoaded) return;
    final s = state as DiscLoaded;
    emit(s.copyWith(isSubmitting: true));
    try {
      final hasil = await repository.submitJawaban(
        mahasiswaId: event.mahasiswaId,
        soalList: s.soalList,
        jawaban: s.jawaban,
      );
      emit(DiscSubmitSuccess(hasil: hasil));
    } catch (e) {
      emit(DiscError(message: e.toString()));
    }
  }
}
