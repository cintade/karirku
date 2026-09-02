import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'widgets/test_card.dart';

/// Model data untuk setiap tes
class TestModel {
  final String id; // 'riasec' | 'sternberg' | 'disc'
  final String title; // "RIASEC"
  final String subtitle; // "— Minat"
  final String type; // "Holland Code"
  final int totalQuestions;
  final int estimatedMinutes;
  final String emoji;
  final Color accentColor;
  bool isDone; // status selesai/belum dari Firestore

  TestModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.totalQuestions,
    required this.estimatedMinutes,
    required this.emoji,
    required this.accentColor,
    this.isDone = false,
  });
}

class TestListScreen extends StatefulWidget {
  const TestListScreen({super.key});

  @override
  State<TestListScreen> createState() => _TestListScreenState();
}

class _TestListScreenState extends State<TestListScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // Daftar 3 tes — data statis, status isDone dinamis dari Firestore
  final List<TestModel> _tests = [
    TestModel(
      id: 'riasec',
      title: 'RIASEC',
      subtitle: '— Minat',
      type: ' Teori Holland',
      totalQuestions: 45,
      estimatedMinutes: 25,
      emoji: '✏️',
      accentColor: const Color(0xFF6C63FF),
    ),
    TestModel(
      id: 'sternberg',
      title: 'Sternberg',
      subtitle: '— Bakat',
      type: 'STAT',
      totalQuestions: 35,
      estimatedMinutes: 60,
      emoji: '⭐',
      accentColor: const Color(0xFFFFC107),
    ),
    TestModel(
      id: 'disc',
      title: 'DISC',
      subtitle: '— Kepribadian',
      type: 'Teori Marston',
      totalQuestions: 24,
      estimatedMinutes: 10,
      emoji: '🔗',
      accentColor: const Color(0xFF43C6AC),
    ),
  ];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTestStatus();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Load status selesai/belum dari Firestore
  // Path: users/{uid}/test_results/{testId}
  // Field: isDone: true/false
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _loadTestStatus() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return;

      for (final test in _tests) {
        final doc = await _firestore
            .collection('users')
            .doc(uid)
            .collection('test_results')
            .doc(test.id)
            .get();

        if (doc.exists) {
          test.isDone = doc.data()?['isDone'] ?? false;
        }
      }
    } catch (e) {
      debugPrint('Error loading test status: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Hitung berapa tes yang sudah selesai
  int get _doneCount => _tests.where((t) => t.isDone).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── App bar ──────────────────────────────────────────
            _buildAppBar(context),

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),

                          // ── Info card ───────────────────────────
                          _buildInfoCard(),
                          const SizedBox(height: 24),

                          // ── Label daftar tes ────────────────────
                          Text(
                            'PILIH TES',
                            style: AppTypography.label.copyWith(
                              color: AppColors.textMedium,
                              letterSpacing: 1.5,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // ── Daftar kartu tes ────────────────────
                          ..._tests.map(
                            (test) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: TestCard(
                                test: test,
                                onTap: () => _navigateToTest(context, test),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // App bar dengan tombol back
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/home',
                (route) => false,
              );
            },
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            color: AppColors.textDark,
          ),
          Text(
            'Tes Psikologi',
            style: AppTypography.heading3.copyWith(fontSize: 18),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Info card — progres berapa tes selesai
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildInfoCard() {
    final total = _tests.length;
    final done = _doneCount;
    final progress = done / total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul
          Text(
            '$total tes ilmiah tersedia',
            style: AppTypography.body.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Selesaikan semua tes untuk analisis karir yang akurat & personal.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMedium,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.inputBorder,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),

          // Label progres
          Text(
            '$done dari $total selesai',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMedium,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Navigasi ke halaman soal tes sesuai id
  // ─────────────────────────────────────────────────────────────────────────
  void _navigateToTest(BuildContext context, TestModel test) {
    switch (test.id) {
      case 'riasec':
        Navigator.pushNamed(context, '/tesflow').then((_) {
          // Refresh status setelah kembali dari tes
          setState(() => _isLoading = true);
          _loadTestStatus();
        });
        break;
      case 'sternberg':
        Navigator.pushNamed(context, '/sternberg').then((_) {
          setState(() => _isLoading = true);
          _loadTestStatus();
        });
        break;
      case 'disc':
        Navigator.pushNamed(context, '/disc').then((_) {
          setState(() => _isLoading = true);
          _loadTestStatus();
        });
        break;
    }
  }
}
