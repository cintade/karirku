import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/app/theme/app_typography.dart';
import 'package:karirku/app/theme/app_dimensions.dart';

/// Menampilkan riwayat tes (RIASEC, Bakat, DISC, dll) yang pernah
/// diselesaikan user, diambil real-time dari Firestore collection
/// 'test_history' (field 'uid' menyimpan id user, 'completedAt' timestamp).
class TestHistoryScreen extends StatelessWidget {
  const TestHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Riwayat Tes', style: TextStyle(color: AppColors.textDark)),
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: uid == null
          ? const Center(child: Text('Anda belum login.'))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('test_history')
                  .where('uid', isEqualTo: uid)
                  .orderBy('completedAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Gagal memuat riwayat tes.'),
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(
                    child: Text('Belum ada riwayat tes.', style: AppTypography.subtitleDark),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppDimens.padding),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppDimens.spacing),
                  itemBuilder: (context, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    final type = data['testType'] ?? 'Tes';
                    final result = data['resultSummary'] ?? '-';
                    final date = (data['completedAt'] as Timestamp?)?.toDate();

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(AppDimens.radius),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type,
                            style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(result, style: AppTypography.bodySmall),
                          if (date != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              '${date.day}/${date.month}/${date.year}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
