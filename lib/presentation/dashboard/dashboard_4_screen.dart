import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'dart:ui';
import 'package:karirku/presentation/onboarding/onboarding_screen.dart';
import 'package:karirku/app/theme/bottom_buttons.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';

class Dashboard4Screen extends StatelessWidget {
  const Dashboard4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // ================= TOP =================
          Container(
            height: 375,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: -60,
                  left: -40,
                  child: _blurOrb(220),
                ),
                Positioned(
                  bottom: -60,
                  right: -40,
                  child: _blurOrb(200),
                ),
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    color: Colors.blue.withOpacity(0.2),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Image.asset(
                      "assets/icons/Roadmap.png",
                      width: 350,
                    ),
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
              child: Padding(
                padding: EdgeInsets.only(top: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ================= TAGS (DITAMBAHKAN) =================
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const [
                            _tag("📘 MK Wajib", AppColors.primary),
                            _tag("💼 Magang", AppColors.green),
                            _tag("📜 Sertifikat", AppColors.orange),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const _tag("📁 Portofolio", AppColors.purple),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ================= TITLE =================
                    const Text("Roadmap Personal yang\nTerstruktur",
                        style: AppTypography.title),

                    const SizedBox(height: 15),

                    // ================= DESC =================
                    const Text(
                        "Dapatkan rencana karier step by step yang \n"
                        "disesuaikan dengan hasil tesmu, termasuk Mk\nprioritas, magang, dan sertifikasi.",
                        style: AppTypography.subtitle),

                    const SizedBox(height: 70),

                    // ================= BUTTONS =================
                    BottomButtons(
                      showBack: true,
                      onNext: () {
                        Navigator.pushNamed(context, '/login');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= BLUR ORB =================
  Widget _blurOrb(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withOpacity(0.08),
      ),
    );
  }
}

// ================= TAG =================
class _tag extends StatelessWidget {
  final String text;
  final Color color;

  const _tag(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
