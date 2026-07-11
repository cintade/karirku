import 'package:flutter/material.dart';
import 'package:karirku/core/services/mapping_service.dart';
import 'package:karirku/presentation/mapping/widgets/mapping_option_card.dart';
import 'package:karirku/presentation/mapping/widgets/stat_summary_card.dart';
import 'mk_to_karir_select_screen.dart';
import 'karir_to_mk_select_screen.dart';

class MappingHomeScreen extends StatefulWidget {
  const MappingHomeScreen({super.key});

  @override
  State<MappingHomeScreen> createState() => _MappingHomeScreenState();
}

class _MappingHomeScreenState extends State<MappingHomeScreen> {
  final MappingService _mappingService = MappingService();

  int _totalMk = 0;
  int _totalKarir = 0;
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final mk = await _mappingService.getTotalMataKuliah();
      final karir = await _mappingService.getTotalKarir();
      if (!mounted) return;
      setState(() {
        _totalMk = mk;
        _totalKarir = karir;
        _loadingStats = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingStats = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FB),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Pilih Mode Mapping',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.grey[800]),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: MappingOptionCard(
                        title: 'MK → Karir',
                        description:
                            'Pilih MK yang sudah diambil, lihat profesi yang paling relevan',
                        icon: Icons.school_outlined,
                        accentColor: const Color(0xFF5B4FE5),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const MkToKarirSelectScreen()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MappingOptionCard(
                        title: 'Karir → MK',
                        description:
                            'Pilih karir yang dituju, lihat MK pendukung yang dibutuhkan',
                        icon: Icons.work_outline,
                        accentColor: const Color(0xFFFF8A5B),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const KarirToMkSelectScreen()),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Ringkasan Data',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.grey[800]),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _loadingStats
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : Row(
                        children: [
                          StatSummaryCard(
                            value: '$_totalMk',
                            label: 'Mata Kuliah',
                            icon: Icons.menu_book_outlined,
                          ),
                          const SizedBox(width: 12),
                          StatSummaryCard(
                            value: '$_totalKarir',
                            label: 'Karir Tersedia',
                            icon: Icons.badge_outlined,
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 36),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6A5AE0), Color(0xFF8B7CF0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center, // ← tengah
        children: [
          // Icon bulat di atas
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.map_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Mapping Mata Kuliah',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Temukan hubungan antara mata kuliah\nyang kamu ambil dengan karir impianmu',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
