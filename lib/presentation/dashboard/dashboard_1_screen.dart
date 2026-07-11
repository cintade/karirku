import 'package:flutter/material.dart';
import 'dashboard_2_screen.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';

class Dashboard1Screen extends StatefulWidget {
  const Dashboard1Screen({super.key});

  @override
  State<Dashboard1Screen> createState() => _Dashboard1ScreenState();
}

class _Dashboard1ScreenState extends State<Dashboard1Screen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // 🔥 GRADIENT BACKGROUND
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
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),

                    const SizedBox(height: 60),

                    // 🎯 ICON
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
                          const Text("🎯", style: TextStyle(fontSize: 75)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 60),

                    const SizedBox(height: 12),

                    // 📝 TITLE
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                              text: "Temukan ", style: AppTypography.title),
                          TextSpan(
                              text: "Karier Impianmu\n",
                              style: AppTypography.bedatitle),
                          TextSpan(
                              text: "Bersama PathWise",
                              style: AppTypography.title),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 📝 DESC
                    const Text(
                        "PathWise membantu kamu memahami potensi diri\n"
                        "dan menemukan jalur karier yang paling sesuai\n"
                        "dengan kepribadian serta kemampuanmu.",
                        style: AppTypography.subtitle),

                    const SizedBox(height: 65),

                    // 🔘 BUTTON (SHADOW DIHAPUS)
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/dashboard2');
                      },
                      child: Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: AppColors.buttonGradient,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text("Selanjutnya →",
                              style: AppTypography.buttontitle),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Center(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/login',
                            (route) => false,
                          );
                        },
                        child: Text(
                          "Lewati semua →",
                          style: AppTypography.subtitle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
