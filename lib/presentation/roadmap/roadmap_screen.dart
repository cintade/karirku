import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ── Sesuaikan path import berikut dengan struktur project KarirKu kamu ──────
import 'package:karirku/data/models/roadmap/roadmap_model.dart';
import 'package:karirku/data/models/roadmap/roadmap_langkah_model.dart';
import 'package:karirku/data/repositories/roadmap/roadmap_repository.dart';
import '../rekomendasi/rekomendasi_karir_data.dart';

/// ═══════════════════════════════════════════════════════════════════════
/// ROADMAP MOBILE SCREEN
/// ═══════════════════════════════════════════════════════════════════════
/// Mengikuti activity diagram "proses roadmap pencapaian karir":
///
///  1. Buka roadmap -> sistem ambil hasil rekomendasi dari database.
///     - Kalau tidak ditemukan -> tampilkan pesan error.
///     - Kalau ditemukan -> tampilkan 3 rekomendasi profesi.
///  2. User melihat & memilih 1 profesi -> sistem terima pilihan,
///     buat roadmap (status awal tiap langkah = belum).
///  3. User melihat roadmap (target semester + status), bisa filter
///     kategori.
///  4. User ubah status langkah -> disimpan ke roadmap_log -> progres
///     roadmap (hitung ulang) -> notif tersimpan.
///
/// Dua kondisi ditangani otomatis lewat StreamBuilder:
///   - Belum pernah pilih karir  -> tampil `_PilihKarirView`
///   - Sudah punya roadmap aktif -> tampil `_RoadmapDetailView`
class RoadmapMobileScreen extends StatefulWidget {
  const RoadmapMobileScreen({super.key});

  @override
  State<RoadmapMobileScreen> createState() => _RoadmapMobileScreenState();
}

class _RoadmapMobileScreenState extends State<RoadmapMobileScreen> {
  final _roadmapRepo = RoadmapRepository();
  final _rekomendasiRepo = RekomendasiKarirRepository();
  late final String _uid;

  @override
  void initState() {
    super.initState();
    _uid = FirebaseAuth.instance.currentUser!.uid;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5FB),
      body: SafeArea(
        child: StreamBuilder<RoadmapModel?>(
          stream: _roadmapRepo.streamRoadmapAktif(_uid),
          builder: (context, snapRoadmap) {
            if (snapRoadmap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final roadmap = snapRoadmap.data;

            // ── Belum ada roadmap aktif -> user harus pilih profesi dulu ──
            if (roadmap == null) {
              return _PilihKarirView(
                uid: _uid,
                rekomendasiRepo: _rekomendasiRepo,
                roadmapRepo: _roadmapRepo,
              );
            }

            // ── Sudah ada roadmap aktif -> tampilkan detail roadmap ───────
            return _RoadmapDetailView(
              uid: _uid,
              roadmap: roadmap,
              roadmapRepo: _roadmapRepo,
            );
          },
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// STEP "Melihat profesi rekomendasi" + "Pilih profesi?"
// ═══════════════════════════════════════════════════════════════════════
class _PilihKarirView extends StatefulWidget {
  final String uid;
  final RekomendasiKarirRepository rekomendasiRepo;
  final RoadmapRepository roadmapRepo;

  const _PilihKarirView({
    required this.uid,
    required this.rekomendasiRepo,
    required this.roadmapRepo,
  });

  @override
  State<_PilihKarirView> createState() => _PilihKarirViewState();
}

class _PilihKarirViewState extends State<_PilihKarirView> {
  late Future<List<RekomendasiKarirItem>?> _future;
  bool _memilih = false;

  @override
  void initState() {
    super.initState();
    _future = widget.rekomendasiRepo.getRekomendasiTersimpan(widget.uid);
  }

  Future<void> _pilihKarir(RekomendasiKarirItem item) async {
    setState(() => _memilih = true);
    try {
      await widget.roadmapRepo.buatRoadmap(
        mahasiswaId: widget.uid,
        karierId: item.karirId,
      );
      // Tidak perlu setState pindah screen manual — StreamBuilder di
      // RoadmapMobileScreen otomatis rebuild ke _RoadmapDetailView begitu
      // dokumen roadmap baru muncul di Firestore.
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat roadmap: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _memilih = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RekomendasiKarirItem>?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final hasil = snap.data;

        // ── "hasil rekomendasi tidak ditemukan" -> pesan error ────────────
        if (hasil == null || hasil.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.info_outline,
                      size: 48, color: Colors.orange),
                  const SizedBox(height: 12),
                  const Text('Hasil Rekomendasi Tidak Ditemukan',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  const Text(
                    'Selesaikan tes RIASEC, DISC, dan Sternberg terlebih '
                    'dahulu untuk mendapatkan rekomendasi karir.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kembali'),
                  ),
                ],
              ),
            ),
          );
        }

        // ── "Menampilkan 3 rekomendasi profesi" ───────────────────────────
        return Column(
          children: [
            AppBar(
              title: const Text('Pilih Karir Tujuanmu'),
              backgroundColor: const Color(0xFFF3F5FB),
              foregroundColor: Colors.black87,
              elevation: 0,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  const Text(
                    'Berdasarkan hasil tesmu, berikut 3 profesi yang paling '
                    'cocok. Pilih salah satu untuk mulai roadmap-mu:',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  ...hasil.map((item) => _KarirPilihCard(
                        item: item,
                        disabled: _memilih,
                        onPilih: () => _pilihKarir(item),
                      )),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _KarirPilihCard extends StatelessWidget {
  final RekomendasiKarirItem item;
  final bool disabled;
  final VoidCallback onPilih;

  const _KarirPilihCard({
    required this.item,
    required this.disabled,
    required this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.namaKarir,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 2),
                Text('${item.skorAkhir.round()}% cocok denganmu',
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: disabled ? null : onPilih,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5B6EF5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Pilih', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// DETAIL ROADMAP — sesuai mockup "Roadmap Karir"
// ═══════════════════════════════════════════════════════════════════════
class _RoadmapDetailView extends StatefulWidget {
  final String uid;
  final RoadmapModel roadmap;
  final RoadmapRepository roadmapRepo;

  const _RoadmapDetailView({
    required this.uid,
    required this.roadmap,
    required this.roadmapRepo,
  });

  @override
  State<_RoadmapDetailView> createState() => _RoadmapDetailViewState();
}

class _RoadmapDetailViewState extends State<_RoadmapDetailView> {
  KategoriLangkah? _filterKategori; // null = "Semua"
  Map<String, dynamic>? _karirData;

  @override
  void initState() {
    super.initState();
    _muatKarir();
  }

  Future<void> _muatKarir() async {
    final doc = await FirebaseFirestore.instance
        .collection('karir')
        .doc(widget.roadmap.karierId)
        .get();
    if (mounted) setState(() => _karirData = doc.data());
  }

  Future<void> _ubahStatus(
    RoadmapLangkah langkah,
    StatusLangkah baru,
    List<RoadmapLangkah> semuaLangkah,
    Map<String, String> statusMapLama,
  ) async {
    try {
      await widget.roadmapRepo.updateStatusDanHitungUlang(
        mahasiswaId: widget.uid,
        langkahId: langkah.docId!,
        statusBaru: baru.firestoreValue,
        semuaLangkah: semuaLangkah,
        statusMapLama: statusMapLama,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data roadmap tersimpan ✓'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Gagal menyimpan, coba lagi'),
            action: SnackBarAction(
              label: 'Coba Lagi',
              onPressed: () =>
                  _ubahStatus(langkah, baru, semuaLangkah, statusMapLama),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final namaKarir = _karirData?['nama'] ?? 'Karir Impianmu';
    final emoji = _karirData?['emoji'] ?? '🚀';

    return StreamBuilder<List<RoadmapLangkah>>(
      stream: widget.roadmapRepo.streamLangkahByKarir(widget.roadmap.karierId),
      builder: (context, snapLangkah) {
        final semuaLangkah = snapLangkah.data ?? [];

        return StreamBuilder<Map<String, String>>(
          stream: widget.roadmapRepo.streamStatusLangkah(widget.uid),
          builder: (context, snapStatus) {
            final statusMap = snapStatus.data ?? {};

            if (snapLangkah.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final progress =
                widget.roadmapRepo.hitungProgress(semuaLangkah, statusMap);
            final selesaiCount = semuaLangkah
                .where((l) => statusMap[l.docId] == 'selesai')
                .length;

            // Kelompokkan langkah per kategori, urutkan sesuai enum,
            // lalu filter kategori kosong dan (opsional) filter chip.
            final groups = <KategoriLangkah, List<RoadmapLangkah>>{};
            for (final kat in KategoriLangkah.values) {
              final items = semuaLangkah
                  .where((l) => l.kategori == kat)
                  .toList()
                ..sort((a, b) => a.urutan.compareTo(b.urutan));
              if (items.isNotEmpty) groups[kat] = items;
            }
            final tampil = _filterKategori == null
                ? groups.entries.toList()
                : groups.entries
                    .where((e) => e.key == _filterKategori)
                    .toList();

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: const Color(0xFFF3F5FB),
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  title: const Text('Roadmap Karir',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: _HeaderProgressCard(
                      namaKarir: namaKarir,
                      emoji: emoji,
                      selesai: selesaiCount,
                      total: semuaLangkah.length,
                      progress: progress,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _FilterKategoriRow(
                    kategoriTersedia: groups.keys.toList(),
                    terpilih: _filterKategori,
                    onPilih: (k) => setState(() => _filterKategori = k),
                  ),
                ),
                if (semuaLangkah.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Admin belum menambahkan langkah roadmap untuk '
                          'karir ini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final entry = tampil[index];
                          return _TahapCard(
                            nomor:
                                KategoriLangkah.values.indexOf(entry.key) + 1,
                            kategori: entry.key,
                            items: entry.value,
                            statusMap: statusMap,
                            onUbahStatus: (langkah, baru) => _ubahStatus(
                              langkah,
                              baru,
                              semuaLangkah,
                              statusMap,
                            ),
                          );
                        },
                        childCount: tampil.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

// ── Kartu header gradient dengan progress bar ──────────────────────────────
class _HeaderProgressCard extends StatelessWidget {
  final String namaKarir;
  final String emoji;
  final int selesai;
  final int total;
  final double progress; // 0.0 - 1.0

  const _HeaderProgressCard({
    required this.namaKarir,
    required this.emoji,
    required this.selesai,
    required this.total,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6C63FF), Color(0xFF4A90E2)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Perjalananmu Menuju\n$namaKarir$emoji',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.3)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('$selesai/$total Tahap ✓',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Filter kategori (chip row) ──────────────────────────────────────────────
class _FilterKategoriRow extends StatelessWidget {
  final List<KategoriLangkah> kategoriTersedia;
  final KategoriLangkah? terpilih;
  final ValueChanged<KategoriLangkah?> onPilih;

  const _FilterKategoriRow({
    required this.kategoriTersedia,
    required this.terpilih,
    required this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    if (kategoriTersedia.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _chip('Semua', terpilih == null, () => onPilih(null)),
          ...kategoriTersedia
              .map((k) => _chip(k.label, terpilih == k, () => onPilih(k))),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: const Color(0xFF5B6EF5),
        labelStyle: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600),
        backgroundColor: Colors.white,
      ),
    );
  }
}

// ── Kartu 1 tahap/kategori roadmap ──────────────────────────────────────────
class _TahapCard extends StatelessWidget {
  final int nomor;
  final KategoriLangkah kategori;
  final List<RoadmapLangkah> items;
  final Map<String, String> statusMap;
  final void Function(RoadmapLangkah, StatusLangkah) onUbahStatus;

  const _TahapCard({
    required this.nomor,
    required this.kategori,
    required this.items,
    required this.statusMap,
    required this.onUbahStatus,
  });

  String get _semesterLabel {
    final smtList = items.map((e) => e.targetSmt).toList()..sort();
    final min = smtList.first, max = smtList.last;
    return min == max ? 'Sem $min' : 'Sem $min-$max';
  }

  // Status agregat tahap: selesai kalau semua item selesai, sedang kalau
  // ada minimal 1 item sedang/selesai, sisanya belum.
  StatusLangkah get _statusAgregat {
    final statuses =
        items.map((l) => StatusLangkahExt.fromString(statusMap[l.docId]));
    if (statuses.every((s) => s == StatusLangkah.selesai)) {
      return StatusLangkah.selesai;
    }
    if (statuses.any((s) => s != StatusLangkah.belum)) {
      return StatusLangkah.sedang;
    }
    return StatusLangkah.belum;
  }

  @override
  Widget build(BuildContext context) {
    final agregat = _statusAgregat;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: agregat == StatusLangkah.sedang
            ? const Color(0xFFEFF3FF)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: agregat == StatusLangkah.sedang
            ? Border.all(color: const Color(0xFF5B6EF5), width: 1.2)
            : null,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _NomorBadge(nomor: nomor, status: agregat),
              const SizedBox(width: 10),
              Expanded(
                child: Text('$nomor. ${kategori.label}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13.5)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_semesterLabel,
                    style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF1565C0),
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map((l) => _LangkahRow(
                langkah: l,
                status: StatusLangkahExt.fromString(statusMap[l.docId]),
                onUbahStatus: (s) => onUbahStatus(l, s),
              )),
        ],
      ),
    );
  }
}

class _NomorBadge extends StatelessWidget {
  final int nomor;
  final StatusLangkah status;
  const _NomorBadge({required this.nomor, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Widget child;
    switch (status) {
      case StatusLangkah.selesai:
        bg = const Color(0xFF43A047);
        child = const Icon(Icons.check, color: Colors.white, size: 16);
        break;
      case StatusLangkah.sedang:
        bg = const Color(0xFF5B6EF5);
        child = Text('$nomor',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700));
        break;
      case StatusLangkah.belum:
        bg = const Color(0xFFE0E0E0);
        child = Text('$nomor',
            style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.w700));
        break;
    }
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: child,
    );
  }
}

class _LangkahRow extends StatelessWidget {
  final RoadmapLangkah langkah;
  final StatusLangkah status;
  final ValueChanged<StatusLangkah> onUbahStatus;

  const _LangkahRow({
    required this.langkah,
    required this.status,
    required this.onUbahStatus,
  });

  @override
  Widget build(BuildContext context) {
    final selesai = status == StatusLangkah.selesai;
    final sedang = status == StatusLangkah.sedang;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _tampilkanPilihanStatus(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selesai ? Icons.check_circle : Icons.circle_outlined,
              size: 18,
              color: selesai ? const Color(0xFF43A047) : Colors.grey.shade400,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    langkah.deskripsi,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: selesai ? Colors.black87 : Colors.black54,
                      decoration: selesai ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (sedang)
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Text('🔵 Sedang Berjalan',
                          style: TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF5B6EF5),
                              fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            ),
            Icon(Icons.expand_more, size: 18, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Future<void> _tampilkanPilihanStatus(BuildContext context) async {
    final dipilih = await showModalBottomSheet<StatusLangkah>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(langkah.deskripsi,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              for (final s in StatusLangkah.values)
                ListTile(
                  leading: Icon(
                    s == status
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: s == status ? const Color(0xFF5B6EF5) : Colors.grey,
                  ),
                  title: Text(s.label),
                  onTap: () => Navigator.pop(context, s),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (dipilih != null && dipilih != status) {
      onUbahStatus(dipilih);
    }
  }
}
