import 'package:cloud_firestore/cloud_firestore.dart';
import 'roadmap_langkah_model.dart';

// ─── Model Roadmap (per mahasiswa per karir) ──────────────────────────────────
// Collection: roadmap
class RoadmapModel {
  final String? docId;
  final String mahasiswaId;
  final String karierId;
  final String statusRoadmap; // aktif / selesai
  final DateTime? tanggalDibuat;
  final DateTime? tglTargetSelesai;

  const RoadmapModel({
    this.docId,
    required this.mahasiswaId,
    required this.karierId,
    this.statusRoadmap = 'aktif',
    this.tanggalDibuat,
    this.tglTargetSelesai,
  });

  factory RoadmapModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return RoadmapModel(
      docId: doc.id,
      mahasiswaId: d['mahasiswa_id'] as String? ?? '',
      karierId: d['karir_id'] as String? ?? '',
      statusRoadmap: d['status_roadmap'] as String? ?? 'aktif',
      tanggalDibuat: (d['tanggal_dibuat'] as Timestamp?)?.toDate(),
      tglTargetSelesai: (d['tgl_target_selesai'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'mahasiswa_id': mahasiswaId,
        'karir_id': karierId,
        'status_roadmap': statusRoadmap,
        'tanggal_dibuat': tanggalDibuat != null
            ? Timestamp.fromDate(tanggalDibuat!)
            : FieldValue.serverTimestamp(),
        'tgl_target_selesai': tglTargetSelesai != null
            ? Timestamp.fromDate(tglTargetSelesai!)
            : null,
      };
}

// ─── Model Roadmap Log ────────────────────────────────────────────────────────
// Collection: roadmap_log
class RoadmapLog {
  final String? docId;
  final String mahasiswaId;
  final String langkahId;
  final String statusBaru; // belum / sedang / selesai
  final String catatan;
  final DateTime? tglUpdate;

  const RoadmapLog({
    this.docId,
    required this.mahasiswaId,
    required this.langkahId,
    required this.statusBaru,
    this.catatan = '',
    this.tglUpdate,
  });

  Map<String, dynamic> toFirestore() => {
        'mahasiswa_id': mahasiswaId,
        'langkah_id': langkahId,
        'status_baru': statusBaru,
        'catatan': catatan,
        'tgl_update': FieldValue.serverTimestamp(),
      };

  factory RoadmapLog.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return RoadmapLog(
      docId: doc.id,
      mahasiswaId: d['mahasiswa_id'] as String? ?? '',
      langkahId: d['langkah_id'] as String? ?? '',
      statusBaru: d['status_baru'] as String? ?? 'belum',
      catatan: d['catatan'] as String? ?? '',
      tglUpdate: (d['tgl_update'] as Timestamp?)?.toDate(),
    );
  }
}
