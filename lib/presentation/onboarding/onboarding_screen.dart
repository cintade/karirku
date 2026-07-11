import 'package:flutter/material.dart';
import 'package:karirku/presentation/auth/login/login_screen.dart';
import '../dashboard/dashboard_1_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:karirku/presentation/auth/login/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    // 🔥 ANIMATION CONTROLLER (PULSE)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FF),
      body: Column(
        children: [
          // ================= HEADER =================
          Container(
            height: 400,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF3B5BDB),
                  Color(0xFF5C7CFA),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // 🔵 ORB BACKGROUND
                Positioned(
                  top: -80,
                  left: -65,
                  child: _blurOrb(295),
                ),
                Positioned(
                  top: -10,
                  right: -50,
                  child: _blurOrb(205),
                ),

                // ================= CONTENT =================
                Align(
                  alignment: Alignment(0, 0.60),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 🔥 LINGKARAN + LOGO + ANIMASI
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // 🔥 LAYER 1 (ANIMASI PULSE)
                            AnimatedBuilder(
                              animation: _scaleAnim,
                              builder: (_, child) {
                                return Transform.scale(
                                  scale: _scaleAnim.value,
                                  child: child,
                                );
                              },
                              child: Container(
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.white.withOpacity(0.20),
                                      Colors.white.withOpacity(0.05),
                                      Colors.transparent,
                                    ],
                                    stops: [
                                      0.0,
                                      0.6,
                                      1.0
                                    ], // 🔥 bikin blur lebih smooth
                                  ),
                                ),
                              ),
                            ),

                            // 🔵 LAYER 2
                            Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.03),
                              ),
                            ),

                            // 🔵 LAYER 3
                            Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.05),
                              ),
                            ),

                            // 🔵 CORE
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.03),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.0),
                                    blurRadius: 60,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                            ),

                            // 🔴 LOGO
                            Container(
                              width: 80,
                              height: 80,
                              child: Image.asset(
                                "assets/icons/maskot.png",
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // TITLE
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: "Selamat Datang di\n",
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              TextSpan(
                                text: "PathWise!",
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: Color.fromARGB(255, 193, 255, 236),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 4),
                        // SUBTITLE
                        Text(
                          "Karir terbaik bukan sekadar kebetulan — ia direncanakan",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),

          // ================= BODY =================
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                children: [
                  _featureTile("🧠", "Tes Psikologi Lengkap",
                      "RIASEC, Sternberg dan DISC"),
                  const SizedBox(height: 14),

                  _featureTile("⚡", "Rekomendasi Karir",
                      "rekomendasi karir yang sesuai dengan hasil tes kamu"),
                  const SizedBox(height: 14),

                  _featureTile(
                      "🧭", "Mapping Mata Kuliah", "susun jalur belajarmu"),
                  const SizedBox(height: 14),

                  _featureTile("🗺️", "Roadmap Karier",
                      "Langkah Konkret menuju tujuanmu"),

                  const SizedBox(height: 20),

                  // BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Dashboard1Screen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: const Color(0xFF3B5BDB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "Mulai Sekarang",
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color.fromARGB(255, 255, 255, 255)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: "Sudah punya akun? ",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        TextSpan(
                          text: "Masuk",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF3B5BDB),
                            fontWeight: FontWeight.w600,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const Dashboard1Screen(),
                                ),
                              );
                            },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  // ================= FEATURE TILE =================
  Widget _featureTile(String emoji, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color.fromARGB(255, 190, 201, 247),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFDDE7FF), // 🔵 biru muda
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }

  // ================= ORB BACKGROUND =================
  Widget _blurOrb(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.06),
      ),
    );
  }
}
