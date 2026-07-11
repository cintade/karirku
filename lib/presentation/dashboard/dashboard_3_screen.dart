import 'package:flutter/material.dart';
import 'dashboard_4_screen.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';
import 'package:karirku/app/theme/bottom_buttons.dart';

class Dashboard3Screen extends StatelessWidget {
  const Dashboard3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // 🔥 BACKGROUND GRADIENT
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.cardGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),

                const SizedBox(height: 40),

                // 🔥 ICON + LAYER (PAKAI IMAGE)
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue.withOpacity(0.03),
                        ),
                      ),
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.15),
                          ),
                        ),
                      ),
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue.withOpacity(0.05),
                        ),
                      ),

                      // 🔥 GANTI ICON JADI IMAGE
                      Image.asset(
                        "assets/images/latar2.png",
                        width: 235,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 70),

                // ================= FEATURES =================
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Dashboard3Screen._feature(
                        "📈", "Real time", AppColors.primary),
                    const SizedBox(width: 8),
                    Dashboard3Screen._feature("🔔", "Terarah", AppColors.green),
                    const SizedBox(width: 8),
                    Dashboard3Screen._feature(
                        "🏆", "Pencapaian", AppColors.orange),
                  ],
                ),

                const SizedBox(height: 20),

                // 📝 TITLE (KIRI, BUKAN CENTER)
                const Text("Pahami Hubungan Antara Mata Kuliah dengan Kariermu",
                    style: AppTypography.title),

                const SizedBox(height: 10),

                // 📝 DESC
                const Text(
                    "Mapping mata kuliah membantu kamu\n"
                    "menyusun langkah belajar yang lebih terarah\n"
                    "untuk mencapai karier impianmu.",
                    style: AppTypography.subtitle),

                const SizedBox(height: 65),

                // 🔘 BUTTONS
                BottomButtons(
                  showBack: true,
                  onNext: () {
                    Navigator.pushNamed(context, '/dashboard4');
                  },
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= FEATURE =================
  static Widget _feature(String icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15), // 🔥 background soft
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color, // 🔥 warna utama
            ),
          ),
        ],
      ),
    );
  }
}
