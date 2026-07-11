import 'dart:async';
import 'package:flutter/material.dart';
import 'package:karirku/presentation/dashboard/dashboard_1_screen.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  double _progress = 0;

  late AnimationController _floatController;
  late AnimationController _ringController;

  late Animation<double> _floatAnim;
  late Animation<double> _ringAnim;

  @override
  void initState() {
    super.initState();

    // FLOATING LOGO
    _floatController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat(reverse: true);

    _floatAnim = Tween(begin: -6.0, end: 6.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // RING ANIMATION
    _ringController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat();

    _ringAnim = Tween(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _ringController, curve: Curves.easeInOut),
    );

    // LOADER
    Timer.periodic(const Duration(milliseconds: 40), (timer) {
      setState(() {
        _progress += 0.02;
      });

      if (_progress >= 1) {
        timer.cancel();
        Navigator.pushReplacementNamed(
          context,
          '/dashboard1',
        );
      }
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.cardGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // 🔵 BLUR ORBS (lebih mirip mockup)
            _blurOrb(
              size: 320,
              top: -60,
              left: -80,
              color: Colors.blue,
            ),
            _blurOrb(
              size: 240,
              bottom: 80,
              right: -60,
              color: Colors.green,
            ),
            _blurOrb(
              size: 180,
              top: 200,
              right: -40,
              color: Colors.purple,
            ),

            // CONTENT
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🔵 RING + LOGO
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // RING 1
                        AnimatedBuilder(
                          animation: _ringAnim,
                          builder: (_, __) {
                            return Transform.scale(
                              scale: _ringAnim.value,
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.blue.withOpacity(0.2),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        // RING 2
                        AnimatedBuilder(
                          animation: _ringController,
                          builder: (_, __) {
                            return Transform.scale(
                              scale: 0.9 + (_ringController.value * 0.2),
                              child: Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.blue.withOpacity(0.15),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        // FLOATING LOGO BOX
                        AnimatedBuilder(
                          animation: _floatAnim,
                          builder: (_, child) {
                            return Transform.translate(
                              offset: Offset(0, _floatAnim.value),
                              child: child,
                            );
                          },
                          child: Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: AppColors.boxGradient,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.35),
                                  blurRadius: 40,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Image.asset(
                                "assets/icons/logo1.png", // 🔥 GANTI SENDIRI
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // APP NAME
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(text: "Path", style: AppTypography.title),
                        TextSpan(text: "Wise", style: AppTypography.bedatitle),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text("Temukan jalur karier terbaik\nuntukmu bersama AI",
                      textAlign: TextAlign.center,
                      style: AppTypography.subtitle),

                  const SizedBox(height: 50),

                  // LOADER
                  Container(
                    width: 50,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _progress,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: AppColors.boxGradient,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 BLUR ORB (KEY FIX)
  Widget _blurOrb({
    required double size,
    double? top,
    double? left,
    double? right,
    double? bottom,
    required Color color,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(0.18),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}
