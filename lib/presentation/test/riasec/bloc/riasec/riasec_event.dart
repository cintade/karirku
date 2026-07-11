import 'package:equatable/equatable.dart';

abstract class RiasecEvent extends Equatable {
  const RiasecEvent();

  @override
  List<Object?> get props => [];
}

/// Load semua soal RIASEC dari Firebase
class LoadSoalRiasecEvent extends RiasecEvent {}

/// User memilih jawaban paired comparison
class AnswerPairedComparisonEvent extends RiasecEvent {
  final String soalId;
  final String chosenRiasecType; // 'A' atau 'B' pilihan (tipe riasec nya)
  final int pilihanIndex; // 0 = A, 1 = B

  const AnswerPairedComparisonEvent({
    required this.soalId,
    required this.chosenRiasecType,
    required this.pilihanIndex,
  });

  @override
  List<Object?> get props => [soalId, chosenRiasecType, pilihanIndex];
}

/// User memilih skor likert (1-5)
class AnswerLikertEvent extends RiasecEvent {
  final String soalId;
  final String tipeRiasec;
  final int skor; // 1-5

  const AnswerLikertEvent({
    required this.soalId,
    required this.tipeRiasec,
    required this.skor,
  });

  @override
  List<Object?> get props => [soalId, tipeRiasec, skor];
}

/// Navigasi ke soal berikutnya
class NextQuestionEvent extends RiasecEvent {}

/// Navigasi ke soal sebelumnya
class PreviousQuestionEvent extends RiasecEvent {}

/// Submit semua jawaban ke Firebase
class SubmitRiasecEvent extends RiasecEvent {
  final String mahasiswaId;

  const SubmitRiasecEvent({required this.mahasiswaId});

  @override
  List<Object?> get props => [mahasiswaId];
}
