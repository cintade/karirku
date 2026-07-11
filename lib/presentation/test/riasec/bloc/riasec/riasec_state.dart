import 'package:equatable/equatable.dart';
import 'package:karirku/data/models/test/soal_riasec_model.dart';

abstract class RiasecState extends Equatable {
  const RiasecState();

  @override
  List<Object?> get props => [];
}

class RiasecInitial extends RiasecState {}

class RiasecLoading extends RiasecState {}

class RiasecLoaded extends RiasecState {
  final List<SoalRiasecModel> soalPaired; // Soal Bagian 1
  final List<SoalRiasecModel> soalLikert; // Soal Bagian 2
  final int currentIndex; // Index soal saat ini dalam bagian aktif
  final bool isLikertSection; // false = paired, true = likert
  final Map<String, dynamic> jawaban; // soalId -> jawaban user
  final bool isSubmitting;

  // Progres gabungan untuk progress bar
  int get totalSoal => soalPaired.length + soalLikert.length;
  int get currentOverallIndex {
    if (!isLikertSection) return currentIndex;
    return soalPaired.length + currentIndex;
  }

  // Soal yang sedang aktif
  SoalRiasecModel? get currentSoal {
    final list = isLikertSection ? soalLikert : soalPaired;
    if (currentIndex >= 0 && currentIndex < list.length) {
      return list[currentIndex];
    }
    return null;
  }

  // Apakah soal saat ini sudah dijawab
  bool get currentSoalAnswered {
    final soal = currentSoal;
    if (soal == null) return false;
    return jawaban.containsKey(soal.id);
  }

  // Apakah ini soal terakhir keseluruhan
  bool get isLastQuestion {
    if (!isLikertSection) return false; // masih ada section likert
    return currentIndex >= soalLikert.length - 1;
  }

  const RiasecLoaded({
    required this.soalPaired,
    required this.soalLikert,
    this.currentIndex = 0,
    this.isLikertSection = false,
    this.jawaban = const {},
    this.isSubmitting = false,
  });

  RiasecLoaded copyWith({
    List<SoalRiasecModel>? soalPaired,
    List<SoalRiasecModel>? soalLikert,
    int? currentIndex,
    bool? isLikertSection,
    Map<String, dynamic>? jawaban,
    bool? isSubmitting,
  }) {
    return RiasecLoaded(
      soalPaired: soalPaired ?? this.soalPaired,
      soalLikert: soalLikert ?? this.soalLikert,
      currentIndex: currentIndex ?? this.currentIndex,
      isLikertSection: isLikertSection ?? this.isLikertSection,
      jawaban: jawaban ?? this.jawaban,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
        soalPaired,
        soalLikert,
        currentIndex,
        isLikertSection,
        jawaban,
        isSubmitting,
      ];
}

class RiasecError extends RiasecState {
  final String message;

  const RiasecError({required this.message});

  @override
  List<Object?> get props => [message];
}

class RiasecSubmitted extends RiasecState {
  final Map<String, int> hasilSkor; // {'R': 12, 'I': 8, ...}

  const RiasecSubmitted({required this.hasilSkor});

  @override
  List<Object?> get props => [hasilSkor];
}
