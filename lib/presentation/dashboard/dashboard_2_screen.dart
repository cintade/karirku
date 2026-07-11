import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'dart:ui';
import 'dashboard_3_screen.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_dimensions.dart';
import 'package:karirku/app/theme/bottom_buttons.dart';

class Dashboard2Screen extends StatelessWidget {
  const Dashboard2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // ================= TOP (IMAGE + BLUR LIKE SPLASH) =================
          Container(
            height: 375,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                // 🔵 BUBBLE KIRI ATAS
                Positioned(
                  top: -60,
                  left: -40,
                  child: _blurOrb(220),
                ),

                // 🔵 BUBBLE KANAN BAWAH
                Positioned(
                  bottom: -60,
                  right: -40,
                  child: _blurOrb(200),
                ),

                // 🔥 BLUR EFFECT
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    color: Colors.blue.withOpacity(0.2),
                  ),
                ),

                // 🖼️ IMAGE RIASEC
                Center(
                  child: Image.asset(
                    "assets/icons/RIASEC.png",
                    width: 220,
                  ),
                ),
              ],
            ),
          ),

          // ================= BOTTOM =================
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  // 🧠 TITLE
                  const Text("Kenali Potensimu Lebih\nDalam",
                      style: AppTypography.title),

                  const SizedBox(height: 10),

                  // 📝 DESC
                  const Text(
                      "3 tes ilmiah: RIASEC (minat), Sternberg (bakat), dan\n"
                      "DISC (kepribadian) untuk gambaran lengkap\ntentang dirimu.",
                      style: AppTypography.subtitle),

                  const SizedBox(height: 20),

                  // ================= FEATURES FULL WIDTH =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Dashboard2Screen._feature("🔬", "RIASEC"),
                      ),
                      Expanded(
                        child: Dashboard2Screen._feature("⭐", "Sternberg"),
                      ),
                      Expanded(
                        child: Dashboard2Screen._feature("🎭", "DISC"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 60),

                  BottomButtons(
                    showBack: true,
                    onNext: () {
                      Navigator.pushNamed(context, '/dashboard3');
                    },
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  // ================= FEATURE =================
  static Widget _feature(String icon, String text) {
    return Container(
      height: 80,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            icon,
            style: const TextStyle(
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // 👇 TAMBAHKAN DI SINI
  Widget _blurOrb(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color.fromARGB(255, 48, 79, 255).withOpacity(0.08),
      ),
    );
  }
}
