import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_dimensions.dart';

/// Baris 3 kartu statistik: Match Score, Kesiapan Akademik, dan progres
/// Roadmap. Dipakai tepat di bawah header ProfileScreen.
class StatRow extends StatelessWidget {
  final double matchScore;
  final double kesiapanAkademik;
  final int roadmapCompleted;
  final int roadmapTotal;

  const StatRow({
    super.key,
    required this.matchScore,
    required this.kesiapanAkademik,
    required this.roadmapCompleted,
    required this.roadmapTotal,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: '${matchScore.toStringAsFixed(0)}%',
            label: 'Match Score',
            color: AppColors.green,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: '${kesiapanAkademik.toStringAsFixed(0)}%',
            label: 'Kesiapan Akademik',
            color: AppColors.colorS,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: '$roadmapCompleted/$roadmapTotal',
            label: 'Roadmap',
            color: AppColors.orange,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textMedium,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
