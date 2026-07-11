import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/app/theme/app_colors.dart';
import '../../../../core/constants/firebase_constants.dart';
import 'package:karirku/data/models/test/soal_riasec_model.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_bloc.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_event.dart';

class LikertScaleWidget extends StatelessWidget {
  final List<SoalRiasecModel> soalList; // Tampilkan beberapa soal sekaligus
  final int startIndex;
  final int soalPerPage;
  final Map<String, dynamic> jawaban;

  const LikertScaleWidget({
    super.key,
    required this.soalList,
    required this.startIndex,
    this.soalPerPage = 3,
    required this.jawaban,
  });

  @override
  Widget build(BuildContext context) {
    final displaySoal = soalList.skip(startIndex).take(soalPerPage).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Instruksi section
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bagian 2 — Skala Likert',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Nyatakan seberapa setuju kamu dengan pernyataan berikut, dari 1 (Sangat Tidak Setuju) hingga 5 (Sangat Setuju)',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Daftar soal likert
          ...displaySoal.asMap().entries.map((entry) {
            return _buildLikertItem(
              context: context,
              soal: entry.value,
              soalNumber: startIndex + entry.key + 1,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLikertItem({
    required BuildContext context,
    required SoalRiasecModel soal,
    required int soalNumber,
  }) {
    final jawabanSoalIni = jawaban[soal.id];
    final int? selectedSkor = jawabanSoalIni?['skor'];
    final String dimensiNama = _getDimensiLabel(soal.tipeRiasec);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selectedSkor != null
              ? AppColors.primary.withOpacity(0.3)
              : AppColors.unselectedBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pernyataan
          Text(
            soal.isiPernyataan,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          // Scale labels header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (i) {
              return SizedBox(
                width: 40,
                child: Text(
                  FirebaseConstants.likertLabels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    color: selectedSkor == (i + 1)
                        ? AppColors.primary
                        : AppColors.textHint,
                    fontWeight: selectedSkor == (i + 1)
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 8),

          // Scale buttons (1-5)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (i) {
              final int skorValue = i + 1;
              final bool isSelected = selectedSkor == skorValue;

              return GestureDetector(
                onTap: () {
                  context.read<RiasecBloc>().add(
                        AnswerLikertEvent(
                          soalId: soal.id,
                          tipeRiasec: soal.tipeRiasec,
                          skor: skorValue,
                        ),
                      );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.likertUnselected,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.unselectedBorder,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$skorValue',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color:
                            isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 10),

          // Terjawab indicator + dimensi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Dimensi badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '● $dimensiNama',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Status
              if (selectedSkor != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle,
                        size: 12, color: AppColors.success),
                    const SizedBox(width: 4),
                    Text(
                      'Terjawab — Dimensi ${soal.tipeRiasec}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )
              else
                Text(
                  'Belum dijawab — Dimensi ${soal.tipeRiasec}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textHint,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _getDimensiLabel(String type) {
    const map = {
      'R': 'Realistic',
      'I': 'Investigative',
      'A': 'Artistic',
      'S': 'Social',
      'E': 'Enterprising',
      'C': 'Conventional',
    };
    return map[type] ?? type;
  }
}
