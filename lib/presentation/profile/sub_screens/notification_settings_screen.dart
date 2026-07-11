import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';

/// Pengaturan notifikasi user. Preferensi disimpan di field
/// 'notificationSettings' pada dokumen users/{uid} di Firestore.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _isLoading = true;
  bool _testReminder = true;
  bool _roadmapUpdate = true;
  bool _promoInfo = false;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = _uid;
    if (uid == null) {
      setState(() => _isLoading = false);
      return;
    }
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final settings =
        (doc.data()?['notificationSettings'] as Map<String, dynamic>?) ?? {};
    setState(() {
      _testReminder = settings['testReminder'] ?? true;
      _roadmapUpdate = settings['roadmapUpdate'] ?? true;
      _promoInfo = settings['promoInfo'] ?? false;
      _isLoading = false;
    });
  }

  Future<void> _persist() async {
    final uid = _uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'notificationSettings': {
        'testReminder': _testReminder,
        'roadmapUpdate': _roadmapUpdate,
        'promoInfo': _promoInfo,
      },
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Notifikasi', style: TextStyle(color: AppColors.textDark)),
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Padding(
              padding: const EdgeInsets.all(AppDimens.padding),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _switchTile(
                      'Pengingat Tes',
                      'Notifikasi saat ada tes yang belum diselesaikan',
                      _testReminder,
                      (v) {
                        setState(() => _testReminder = v);
                        _persist();
                      },
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    _switchTile(
                      'Update Roadmap',
                      'Notifikasi progres roadmap karir Anda',
                      _roadmapUpdate,
                      (v) {
                        setState(() => _roadmapUpdate = v);
                        _persist();
                      },
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    _switchTile(
                      'Info & Promo',
                      'Informasi dan penawaran terbaru dari KarirKu',
                      _promoInfo,
                      (v) {
                        setState(() => _promoInfo = v);
                        _persist();
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _switchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      activeColor: AppColors.primary,
      title: Text(title, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: AppTypography.bodySmall),
      value: value,
      onChanged: onChanged,
    );
  }
}
