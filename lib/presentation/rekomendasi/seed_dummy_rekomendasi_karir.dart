import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// ═══════════════════════════════════════════════════════════════════════
/// SCRIPT SEED DATA DUMMY — HANYA UNTUK TESTING/DEVELOPMENT
/// ═══════════════════════════════════════════════════════════════════════
/// Fungsi ini mengisi data dummy ke Firestore untuk akun mahasiswa yang
/// SEDANG LOGIN saat ini, supaya kamu bisa langsung buka halaman
/// HasilRekomendasiScreen tanpa perlu mengerjakan tes RIASEC/DISC/Sternberg
/// dari awal.
///
/// CARA PAKAI:
/// 1. Pastikan sudah login sebagai akun mahasiswa test di app.
/// 2. Panggil `await seedDummyRekomendasi();` dari mana saja yang mudah
///    diakses (lihat contoh tombol debug di bawah file ini).
/// 3. Setelah data muncul dan tampilan sudah oke, HAPUS pemanggilan ini
///    dari kode kamu — ini bukan untuk dipakai di production.
///
/// ⚠️ PENTING: kr_id di bawah ("karir_001", "karir_015", "karir_007")
/// HARUS SUDAH ADA sebagai Document ID asli di collection `karir` kamu.
/// Ganti ID di bawah sesuai Document ID karir yang benar-benar ada di
/// Firestore kamu, atau script ini akan gagal ambil nama/emoji karirnya.
Future<void> seedDummyRekomendasi({
  List<String> krIds = const ['karir_001', 'karir_015', 'karir_007'],
}) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) {
    throw Exception('Belum login. Login dulu sebagai akun mahasiswa test.');
  }

  final db = FirebaseFirestore.instance;

  // ── 1. Ambil data karir asli dari Firestore (biar nama/emoji akurat) ───
  final karirDocs = await Future.wait(
    krIds.map((id) => db.collection('karir').doc(id).get()),
  );

  final karirData = <String, Map<String, dynamic>>{};
  for (var i = 0; i < krIds.length; i++) {
    if (karirDocs[i].exists) {
      karirData[krIds[i]] = karirDocs[i].data()!;
    } else {
      // Fallback kalau ID karir belum ada — biar script tetap jalan
      karirData[krIds[i]] = {
        'nama': 'Karir Dummy ${i + 1}',
        'emoji': '💼',
      };
    }
  }

  // ── 1b. Seed sertifikasi_diambil (BARU, opsional) ────────────────────
  // Contoh: mahasiswa dummy sudah LULUS skema Web Developer. Document id
  // HARUS sama dengan SkemaSertifikasi.key (lihat sertifikasi_model.dart),
  // di sini 'webDeveloper' — bukan label tampilan 'Web Developer'.
  await db
      .collection('data_akademik')
      .doc(uid)
      .collection('sertifikasi_diambil')
      .doc('webDeveloper')
      .set({
    'mahasiswaId': uid,
    'skema': 'webDeveloper',
    'status': 'lulus',
    'tanggalUji': Timestamp.now(),
    'noSertifikat': 'DUMMY-CERT-001',
    'updatedAt': DateTime.now().millisecondsSinceEpoch,
  });

  // ── 2. Seed hasil_riasec ─────────────────────────────────────────────
  await db.collection('hasil_riasec').doc(uid).set({
    'mahasiswa_id': uid,
    'skor_R': 12,
    'skor_I': 18,
    'skor_A': 8,
    'skor_S': 10,
    'skor_E': 6,
    'skor_C': 7,
    'tipe_dominan': 'IR',
    'deskripsi': 'Kombinasi Investigative-Realistic: suka menganalisis dan '
        'memecahkan masalah teknis secara sistematis.',
    'skor_pc': {'R': 6, 'I': 9, 'A': 4, 'S': 5, 'E': 3, 'C': 3},
    'skor_likert': {'R': 6, 'I': 9, 'A': 4, 'S': 5, 'E': 3, 'C': 4},
    'skor_gabungan': {'R': 12, 'I': 18, 'A': 8, 'S': 10, 'E': 6, 'C': 7},
    'tanggal_tes': FieldValue.serverTimestamp(),
  });

  // ── 3. Seed hasil_disc ───────────────────────────────────────────────
  await db.collection('hasil_disc').doc(uid).set({
    'mahasiswa_id': uid,
    'skor_D': 14,
    'skor_I': 9,
    'skor_S': 7,
    'skor_C': 11,
    'tipe_dominan': 'D',
    'deskripsi': 'Dominance: tegas, suka tantangan, cepat mengambil '
        'keputusan.',
    'tanggal_tes': FieldValue.serverTimestamp(),
  });

  // ── 4. Seed hasil_bakat (Sternberg) ──────────────────────────────────
  // Sesuai skema asli HasilBakatModel: skor_perkategori adalah MAP,
  // bukan 3 field terpisah.
  await db.collection('hasil_bakat').doc(uid).set({
    'mahasiswa_id': uid,
    'skor_persubtes': {
      'Analitis-Figural': 80,
      'Analitis-Kuantitatif': 75,
      'Analitis-Verbal': 70,
      'Kreatif-Figural': 55,
      'Kreatif-Kuantitatif': 50,
      'Kreatif-Verbal': 45,
      'Praktis-Figural': 65,
      'Praktis-Kuantitatif': 60,
      'Praktis-Verbal': 58,
    },
    'skor_perkategori': {
      'analitis': 75,
      'kreatif': 50,
      'praktis': 61,
    },
    'total_skor': 558,
    'kategori_hasil': 'Analitis-Figural',
    'deskripsi': 'Dominan Analitis: suka menganalisis pola dan memecahkan '
        'masalah secara logis dan sistematis.',
    'tanggal_tes': FieldValue.serverTimestamp(),
  });

  // ── 5. Seed kandidat_profesi ─────────────────────────────────────────
  await db.collection('kandidat_profesi').doc(uid).set({
    'karir_ids': krIds,
    'created_at': FieldValue.serverTimestamp(),
  });

  // ── 6. Seed ranking_profil_matching ──────────────────────────────────
  final skorPm = [87.5, 72.0, 65.3];
  await db.collection('ranking_profil_matching').doc(uid).set({
    'ranking': [
      for (var i = 0; i < krIds.length; i++)
        {'karir_id': krIds[i], 'skor': skorPm[i]},
    ],
    'created_at': FieldValue.serverTimestamp(),
  });

  // ── 7. Seed hasil_saw ─────────────────────────────────────────────────
  final persenSaw = [90.0, 78.5, 60.0];
  await db.collection('hasil_saw').doc(uid).set({
    'hasil': [
      for (var i = 0; i < krIds.length; i++)
        {'karir_id': krIds[i], 'persen': persenSaw[i]},
    ],
    'created_at': FieldValue.serverTimestamp(),
  });

  // ── 8. Seed rekomendasi_karir (hasil akhir, ini yang tampil di UI) ────
  await db.collection('rekomendasi_karir').doc(uid).set({
    'rekomendasi': [
      for (var i = 0; i < krIds.length; i++)
        {
          'karir_id': krIds[i],
          'nama_karir': karirData[krIds[i]]!['nama'] ?? 'Karir ${i + 1}',
          'emoji': karirData[krIds[i]]!['emoji'] ?? '💼',
          'skor_profile_matching': skorPm[i],
          'persen_kesiapan_akademik': persenSaw[i],
          'skor_akhir': (skorPm[i] * 0.6) + (persenSaw[i] * 0.4),
          'label_kecocokan': 'IR · D',
        },
    ],
    'created_at': FieldValue.serverTimestamp(),
  });
}

/// ═══════════════════════════════════════════════════════════════════════
/// CONTOH TOMBOL DEBUG — tempel sementara di screen mana saja (misal
/// profile screen atau home screen) untuk trigger seed data. HAPUS setelah
/// selesai testing.
/// ═══════════════════════════════════════════════════════════════════════
///
/// import 'package:flutter/material.dart';
/// import 'seed_dummy_rekomendasi.dart';
///
/// ElevatedButton(
///   onPressed: () async {
///     try {
///       await seedDummyRekomendasi();
///       ScaffoldMessenger.of(context).showSnackBar(
///         const SnackBar(content: Text('✅ Data dummy berhasil dibuat!')),
///       );
///     } catch (e) {
///       ScaffoldMessenger.of(context).showSnackBar(
///         SnackBar(content: Text('❌ Gagal: $e')),
///       );
///     }
///   },
///   child: const Text('🧪 Seed Data Dummy Rekomendasi'),
/// )
