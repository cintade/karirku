import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';

/// Tiga chip ringkasan tipe dominan user: RIASEC, Bakat, dan DISC.
/// Dipakai di kartu "TIPE DOMINAN" pada ProfileScreen.
class TestSummaryChips extends StatelessWidget {
  final String riasecCode;
  final String bakatDominan;
  final String discCode;

  const TestSummaryChips({
    super.key,
    required this.riasecCode,
    required this.bakatDominan,
    required this.discCode,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip('RIASEC: $riasecCode', AppColors.purple),
        _chip('Bakat: $bakatDominan', AppColors.orange),
        _chip('DISC: $discCode', AppColors.green),
      ],
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
