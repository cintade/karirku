import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/data/models/test/soal_riasec_model.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_bloc.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PairedComparisonWidget extends StatelessWidget {
  final SoalRiasecModel soal;
  final int soalNumber;  // nomor dari keseluruhan soal bagian ini
  final int totalSoal;
  final Map<String, dynamic> jawaban; // jawaban user saat ini

  const PairedComparisonWidget({
    super.key,
    required this.soal,
    required this.soalNumber,
    required this.totalSoal,
    required this.jawaban,
  });

  @override
  Widget build(BuildContext context) {
    final jawabanSoalIni = jawaban[soal.id];
    final int? selectedIndex = jawabanSoalIni?['pilihan_index'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nomor soal
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              children: [
                TextSpan(
                  text: 'Soal ${soalNumber} ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: 'dari $totalSoal'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Instruksi
          const Text(
            'Dari dua pilihan di bawah ini, pilih satu kegiatan yang paling menarik dan paling menggambarkan dirimu.',
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 20),

          // Pilihan A
          _buildPilihanCard(
            context: context,
            index: 0,
            label: 'A',
            text: soal.pilihanA?.isiPernyataan ?? '',
            tipeRiasec: soal.pilihanA?.tipeRiasec ?? '',
            isSelected: selectedIndex == 0,
          ),

          // Pemisah "atau"
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                    child: Divider(color: AppColors.divider, thickness: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'atau',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                ),
                Expanded(
                    child: Divider(color: AppColors.divider, thickness: 1)),
              ],
            ),
          ),

          // Pilihan B
          _buildPilihanCard(
            context: context,
            index: 1,
            label: 'B',
            text: soal.pilihanB?.isiPernyataan ?? '',
            tipeRiasec: soal.pilihanB?.tipeRiasec ?? '',
            isSelected: selectedIndex == 1,
          ),

          const SizedBox(height: 16),

          // Teks "Tidak ada jawaban benar atau salah..."
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 16, color: Color(0xFFF59E0B)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tidak ada jawaban benar atau salah. Pilih yang paling mencerminkan dirimu.',
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFF92400E),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Dimensi yang diukur
          if (soal.dimensiDiukur != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dimensi yang diukur: ${soal.dimensiDiukur}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                ),
                // Terjawab indicator
                if (selectedIndex != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle,
                            size: 12, color: AppColors.success),
                        SizedBox(width: 4),
                        Text(
                          'Terjawab',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.success,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPilihanCard({
    required BuildContext context,
    required int index,
    required String label,
    required String text,
    required String tipeRiasec,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        context.read<RiasecBloc>().add(
              AnswerPairedComparisonEvent(
                soalId: soal.id,
                chosenRiasecType: tipeRiasec,
                pilihanIndex: index,
              ),
            );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.selectedBackground
              : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                isSelected ? AppColors.selectedBorder : AppColors.unselectedBorder,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label badge A/B
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Teks pernyataan
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textPrimary,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            // Checkmark
            if (isSelected)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
