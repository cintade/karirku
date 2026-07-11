import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import '../home_controller.dart';

/// Widget header "Selamat Pagi, Halo Budi! 👋"
/// Menampilkan sapaan dinamis + avatar inisial user
class GreetingHeader extends StatelessWidget {
  final HomeController controller;

  const GreetingHeader({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Teks sapaan + nama ──────────────────────────────────
          Expanded(
            child: controller.isLoadingUser
                ? _buildSkeleton()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // "Selamat Pagi ☀️"
                      Row(
                        children: [
                          Text(
                            controller.greetingEmoji,
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            controller.greeting,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMedium,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),

                      // "Halo, Budi! 👋"
                      Text(
                        'Halo, ${controller.firstName}! 👋',
                        style: AppTypography.heading3.copyWith(
                          fontSize: 20,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      // "Teknik Informatika, Semester 7"
                      Text(
                        '${controller.studyProgram}, Semester ${controller.semester}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
          ),

          const SizedBox(width: 12),

          // ── Avatar inisial user ─────────────────────────────────
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: AppColors.buttonGradient1,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                controller.userInitials,
                style: AppTypography.labelWhite.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Skeleton loading saat data belum siap
  Widget _buildSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonBox(width: 100, height: 12),
        const SizedBox(height: 6),
        _SkeletonBox(width: 160, height: 20),
        const SizedBox(height: 4),
        _SkeletonBox(width: 140, height: 12),
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  const _SkeletonBox({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
