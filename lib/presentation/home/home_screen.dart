import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/presentation/mapping/mapping_home_screen.dart';
import 'package:karirku/presentation/profile/profile_screen.dart';
import 'package:karirku/presentation/roadmap/roadmap_screen.dart';
import 'home_controller.dart';
import 'widgets/bottom_nav_bar.dart';
import 'widgets/greeting_header.dart';
import 'widgets/career_target_card.dart';
import 'widgets/quick_action_grid.dart';
import 'widgets/recent_activity_list.dart';
import 'package:karirku/presentation/test/test_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HomeController();
    // Rebuild saat controller notify (data user masuk)
    _controller.addListener(_onControllerUpdate);
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  // ── Halaman sesuai tab yang aktif ─────────────────────────────────────────
  Widget _buildBody() {
    switch (_controller.currentIndex) {
      case 0:
        return _buildBerandaTab();
      case 1:
        return const TestListScreen();
      case 2:
        return const MappingHomeScreen();
      case 3:
        return const RoadmapMobileScreen();
      case 4:
        return const ProfileScreen();

      default:
        return _buildBerandaTab();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Tab Beranda (home)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildBerandaTab() {
    return RefreshIndicator(
      onRefresh: _controller.refresh,
      color: AppColors.primary,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                GreetingHeader(controller: _controller),
                CareerTargetCard(controller: _controller),
                QuickActionGrid(
                  onTabChange: (index) {
                    _controller.setTab(index);
                  },
                ),
                RecentActivityList(controller: _controller),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Placeholder tab (Tes, Mapping, Roadmap, Profil)
  // Ganti dengan screen masing-masing nanti
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPlaceholderTab(String title, String emoji) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'Halaman $title',
            style: AppTypography.heading3,
          ),
          const SizedBox(height: 6),
          Text(
            'Sedang dalam pengembangan',
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: _buildBody(),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _controller.currentIndex,
        onTap: (index) {
          _controller.setTab(index);
        },
      ),
    );
  }
}
