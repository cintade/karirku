import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Data aktivitas terbaru user
class RecentActivity {
  final String title;
  final String subtitle;
  final String badge; // "Selesai", "Aktif", "Baru"
  final String iconEmoji;

  const RecentActivity({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.iconEmoji,
  });
}

class HomeController extends ChangeNotifier {
  bool _isDisposed = false;

  void safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  // ── Tab index bottom nav ──────────────────────────────────────────────────
  int currentIndex = 0;

  void setTab(int index) {
    currentIndex = index;
    safeNotify();
  }

  // ── User data dari Firestore ──────────────────────────────────────────────
  String firstName = '';
  String lastName = '';
  String studyProgram = '';
  String semester = '';
  bool isLoadingUser = true;

  // ── Karir target & kesiapan ───────────────────────────────────────────────
  String careerTarget = 'Software Engineer';
  int academicReadiness = 65;

  // ── Aktivitas terbaru ─────────────────────────────────────────────────────
  List<RecentActivity> recentActivities = [];
  bool isLoadingActivities = true;
  Stream<List<RecentActivity>>? activitiesStream;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  HomeController() {
    _loadUserData();
  }

  // ── Sapaan dinamis ────────────────────────────────────────────────────────
  String get greeting {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Selamat Pagi';
    if (hour >= 12 && hour < 15) return 'Selamat siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  String get greetingEmoji {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return '☀️';
    if (hour >= 12 && hour < 15) return '🌤️';
    if (hour >= 15 && hour < 18) return '🌇';
    return '🌙';
  }

  String get userInitials {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$f$l';
  }

  // ── Load user data ────────────────────────────────────────────────────────
  Future<void> _loadUserData() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return;

      final doc = await _firestore.collection('users').doc(uid).get();
      if (_isDisposed) return;

      if (doc.exists) {
        final data = doc.data()!;
        firstName = data['firstName'] ?? '';
        lastName = data['lastName'] ?? '';
        studyProgram = data['studyProgram'] ?? '';
        semester = data['semester'] ?? '';
      }

      isLoadingUser = false;
      safeNotify();

      if (_isDisposed) return;
      _setupActivitiesStream(uid);

      if (_isDisposed) return;
      await _loadCareerData(uid);
    } catch (e) {
      if (_isDisposed) return;
      isLoadingUser = false;
      safeNotify();
      debugPrint('Error loading user: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Stream aktivitas — TANPA orderBy (sort client-side) agar tidak perlu
  // Firestore composite index
  // ─────────────────────────────────────────────────────────────────────────
  void _setupActivitiesStream(String uid) {
    activitiesStream = _firestore
        .collection('users')
        .doc(uid)
        .collection('activities')
        .snapshots()
        .map((snapshot) {
      debugPrint('📋 activities count: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        return [
          const RecentActivity(
            title: 'Belum ada aktivitas',
            subtitle: 'Mulai tes untuk melihat aktivitasmu',
            badge: 'Baru',
            iconEmoji: '📋',
          ),
        ];
      }

      // Sort client-side: terbaru di atas
      final docs = snapshot.docs.toList()
        ..sort((a, b) {
          final aTime = a.data()['createdAt'];
          final bTime = b.data()['createdAt'];
          if (aTime == null) return 1;
          if (bTime == null) return -1;
          return (bTime as Timestamp).compareTo(aTime as Timestamp);
        });

      return docs.take(5).map((doc) {
        final d = doc.data();
        return RecentActivity(
          title: d['title'] ?? '',
          subtitle: d['subtitle'] ?? '',
          badge: d['badge'] ?? 'Baru',
          iconEmoji: d['icon'] ?? '📋',
        );
      }).toList();
    });

    isLoadingActivities = false;
    safeNotify();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Log aktivitas baru ke Firestore
  // Dipanggil dari TesFlowScreen setiap tes selesai
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> logActivity({
    required String title,
    required String subtitle,
    required String badge,
    required String iconEmoji,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      debugPrint('⚠️ logActivity: uid null, user belum login');
      return;
    }
    debugPrint('📝 logActivity: $title');
    await _firestore.collection('users').doc(uid).collection('activities').add({
      'title': title,
      'subtitle': subtitle,
      'badge': badge,
      'icon': iconEmoji,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Load career data ──────────────────────────────────────────────────────
  // Diambil dari koleksi `rekomendasi_karir/{uid}`, yaitu hasil rekomendasi
  // final yang sama seperti yang tampil di HasilRekomendasiScreen (kandidat
  // #1 dalam array `rekomendasi`, karena list itu sudah diurutkan dari yang
  // skor_akhir tertinggi). `academicReadiness` sengaja pakai
  // `persen_kesiapan_akademik` (BUKAN skor_akhir) supaya sesuai dengan label
  // "Kesiapan Akademik" di card ini.
  Future<void> _loadCareerData(String uid) async {
    try {
      final doc =
          await _firestore.collection('rekomendasi_karir').doc(uid).get();

      if (_isDisposed) return;

      if (doc.exists) {
        final data = doc.data()!;
        final rekomendasi =
            List<Map<String, dynamic>>.from(data['rekomendasi'] ?? []);

        if (rekomendasi.isNotEmpty) {
          final top = rekomendasi.first;
          careerTarget = top['nama_karir'] ?? 'Software Engineer';
          academicReadiness =
              ((top['persen_kesiapan_akademik'] as num?) ?? 65).round();
          safeNotify();
        }
      }
    } catch (e) {
      debugPrint('Error loading career data: $e');
    }
  }

  // ── Refresh manual ────────────────────────────────────────────────────────
  Future<void> refresh() async {
    isLoadingUser = true;
    isLoadingActivities = true;
    safeNotify();
    await _loadUserData();
  }
}
