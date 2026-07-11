import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/data/models/test/sternberg_model.dart.dart';
import 'package:karirku/data/repositories/test/sternberg_repository.dart';

// ══════════════════════════════════════════════════════════════
// EVENTS
// ══════════════════════════════════════════════════════════════
abstract class SternbergEvent extends Equatable {
  const SternbergEvent();
  @override
  List<Object?> get props => [];
}

class LoadSternbergEvent extends SternbergEvent {
  final String mahasiswaId;
  const LoadSternbergEvent({required this.mahasiswaId});
  @override
  List<Object?> get props => [mahasiswaId];
}

class JawabSternbergEvent extends SternbergEvent {
  final String docId; // docId soal di Firestore
  final String pilihan; // 'A'/'B'/'C'/'D'
  const JawabSternbergEvent({required this.docId, required this.pilihan});
  @override
  List<Object?> get props => [docId, pilihan];
}

class NextSoalSternbergEvent extends SternbergEvent {}

class PrevSoalSternbergEvent extends SternbergEvent {}

class SubmitSternbergEvent extends SternbergEvent {
  final String mahasiswaId;
  const SubmitSternbergEvent({required this.mahasiswaId});
  @override
  List<Object?> get props => [mahasiswaId];
}

// ══════════════════════════════════════════════════════════════
// STATES
// ══════════════════════════════════════════════════════════════
abstract class SternbergState extends Equatable {
  const SternbergState();
  @override
  List<Object?> get props => [];
}

class SternbergInitial extends SternbergState {}

class SternbergLoading extends SternbergState {}

class SternbergLoaded extends SternbergState {
  final List<SoalSternbergModel> soalList;
  final int currentIndex;
  final Map<String, String> jawaban; // soalId -> pilihan
  final bool isSubmitting;

  const SternbergLoaded({
    required this.soalList,
    required this.currentIndex,
    required this.jawaban,
    this.isSubmitting = false,
  });

  SoalSternbergModel get currentSoal => soalList[currentIndex];
  int get totalSoal => soalList.length;
  bool get isFirst => currentIndex == 0;
  bool get isLast => currentIndex == soalList.length - 1;
  bool get semuaDijawab => jawaban.length == soalList.length;
  String? get jawabanSaat => jawaban[currentSoal.docId];
  int get jumlahDijawab => jawaban.length;

  // Progress per kategori
  int get totalAnalitis =>
      soalList.where((s) => s.dimensi == 'analitis').length;
  int get totalKreatif => soalList.where((s) => s.dimensi == 'kreatif').length;
  int get totalPraktis => soalList.where((s) => s.dimensi == 'praktis').length;

  SternbergLoaded copyWith({
    int? currentIndex,
    Map<String, String>? jawaban,
    bool? isSubmitting,
  }) {
    return SternbergLoaded(
      soalList: soalList,
      currentIndex: currentIndex ?? this.currentIndex,
      jawaban: jawaban ?? this.jawaban,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [soalList, currentIndex, jawaban, isSubmitting];
}

class SternbergError extends SternbergState {
  final String message;
  const SternbergError({required this.message});
  @override
  List<Object?> get props => [message];
}

class SternbergSubmitSuccess extends SternbergState {
  final HasilSternberg hasil;
  const SternbergSubmitSuccess({required this.hasil});
  @override
  List<Object?> get props => [hasil];
}

// ══════════════════════════════════════════════════════════════
// BLOC
// ══════════════════════════════════════════════════════════════
class SternbergBloc extends Bloc<SternbergEvent, SternbergState> {
  final SternbergRepository repository;

  SternbergBloc({required this.repository}) : super(SternbergInitial()) {
    on<LoadSternbergEvent>(_onLoad);
    on<JawabSternbergEvent>(_onJawab);
    on<NextSoalSternbergEvent>(_onNext);
    on<PrevSoalSternbergEvent>(_onPrev);
    on<SubmitSternbergEvent>(_onSubmit);
  }

  Future<void> _onLoad(
      LoadSternbergEvent event, Emitter<SternbergState> emit) async {
    emit(SternbergLoading());
    try {
      final soalList = await repository.getSoal();
      emit(SternbergLoaded(
        soalList: soalList,
        currentIndex: 0,
        jawaban: {},
      ));
    } catch (e) {
      emit(SternbergError(message: e.toString()));
    }
  }

  void _onJawab(JawabSternbergEvent event, Emitter<SternbergState> emit) {
    if (state is! SternbergLoaded) return;
    final s = state as SternbergLoaded;
    final updated = Map<String, String>.from(s.jawaban)
      ..[event.docId] = event.pilihan;
    emit(s.copyWith(jawaban: updated));
  }

  void _onNext(NextSoalSternbergEvent event, Emitter<SternbergState> emit) {
    if (state is! SternbergLoaded) return;
    final s = state as SternbergLoaded;
    if (!s.isLast) emit(s.copyWith(currentIndex: s.currentIndex + 1));
  }

  void _onPrev(PrevSoalSternbergEvent event, Emitter<SternbergState> emit) {
    if (state is! SternbergLoaded) return;
    final s = state as SternbergLoaded;
    if (!s.isFirst) emit(s.copyWith(currentIndex: s.currentIndex - 1));
  }

  Future<void> _onSubmit(
      SubmitSternbergEvent event, Emitter<SternbergState> emit) async {
    if (state is! SternbergLoaded) return;
    final s = state as SternbergLoaded;
    emit(s.copyWith(isSubmitting: true));
    try {
      final hasil = await repository.submitJawaban(
        mahasiswaId: event.mahasiswaId,
        soalList: s.soalList,
        jawaban: s.jawaban,
      );
      emit(SternbergSubmitSuccess(hasil: hasil));
    } catch (e) {
      emit(SternbergError(message: e.toString()));
    }
  }
}
