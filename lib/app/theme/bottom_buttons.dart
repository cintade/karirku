import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';

class BottomButtons extends StatelessWidget {
  final bool showBack;
  final VoidCallback onNext;

  const BottomButtons({
    super.key,
    this.showBack = true,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 🔙 BUTTON KEMBALI
        if (showBack) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                height: AppDimens.buttonHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                  border: Border.all(color: AppColors.pinggir),
                ),
                child: Center(
                  child: Text(
                    "Kembali",
                    style: AppTypography.button2title,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: AppDimens.spacing),
        ],

        // 🔥 BUTTON LANJUT
        Expanded(
          child: GestureDetector(
            onTap: onNext,
            child: Container(
              height: AppDimens.buttonHeight,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.secondary,
                  ],
                ),
                borderRadius: BorderRadius.circular(AppDimens.radius),
              ),
              child: Center(
                child: Text(
                  "Lanjut →",
                  style: AppTypography.buttontitle,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
