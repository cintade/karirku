import 'package:flutter/material.dart';
import 'package:karirku/data/models/mapping/karir_model.dart';
import 'package:karirku/data/models/mapping/mapping_result_models.dart';
import 'package:karirku/core/services/mapping_service.dart';
import 'package:karirku/presentation/home/home_screen.dart';
import 'package:karirku/presentation/mapping/mapping_home_screen.dart';
import 'widgets/circular_gauge.dart';
import 'karir_to_mk_select_screen.dart';

/// Layar "MK Pendukung" — detail kesiapan menuju satu karir, dipecah
/// per pita prioritas (Tinggi/Sedang/Opsional), dengan status
/// Selesai/Belum Diambil berdasarkan [mkSudahDiambil].
class KarirToMkResultScreen extends StatefulWidget {
  final Karir karir;

  /// Nama-nama MK yang sudah ditandai user sebagai "sudah diambil"
  /// (mis. dari layar MK → Karir sebelumnya). Kosongkan kalau user
  /// masuk langsung lewat alur Karir → MK tanpa data ini.
  final List<String> mkSudahDiambil;

  const KarirToMkResultScreen(
      {super.key, required this.karir, this.mkSudahDiambil = const []});

  @override
  State<KarirToMkResultScreen> createState() => _KarirToMkResultScreenState();
}

class _KarirToMkResultScreenState extends State<KarirToMkResultScreen> {
  final MappingService _service = MappingService();
  late Future<KesiapanDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.getKesiapanDetail(widget.karir, widget.mkSudahDiambil);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      body: FutureBuilder<KesiapanDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }
          final detail = snapshot.data!;

          return Column(
            children: [
              _buildHeader(detail),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (detail.tinggi.isNotEmpty)
                      _buildSection('Prioritas Tinggi', detail.tinggi),
                    if (detail.sedang.isNotEmpty)
                      _buildSection('Prioritas Sedang', detail.sedang),
                    if (detail.opsional.isNotEmpty)
                      _buildSection('Opsional', detail.opsional,
                          isOpsional: true),
                    if (detail.tinggi.isEmpty &&
                        detail.sedang.isEmpty &&
                        detail.opsional.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                              'Karir ini belum punya mata kuliah pendukung',
                              style: TextStyle(color: Colors.grey[600])),
                        ),
                      ),
                  ],
                ),
              ),
              _buildFooterButtons(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(KesiapanDetail detail) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            colors: [Color(0xFF1F9254), Color(0xFF3DBE7A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                const Text('MK Pendukung',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 44),
              child: Text(
                'Daftar mata kuliah yang direkomendasikan untuk mencapai target profesi: ${widget.karir.nama}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  CircularGauge(
                      percent: detail.percent, color: Colors.white, size: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kesiapan menuju ${widget.karir.nama}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                            '${detail.matchedWajib} dari ${detail.totalWajib} mata kuliah terpenuhi',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11.5)),
                        if (detail.opsionalBelum > 0)
                          Text(
                              '${detail.opsionalBelum} kursus opsional belum diambil',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 11.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<MkPendukungItem> items,
      {bool isOpsional = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[500],
                  letterSpacing: 0.5)),
          const SizedBox(height: 10),
          ...items.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child:
                    _buildItemRow(e.key + 1, e.value, isOpsional: isOpsional),
              )),
        ],
      ),
    );
  }

  Widget _buildItemRow(int nomor, MkPendukungItem item,
      {bool isOpsional = false}) {
    final mk = item.mataKuliah;
    final namaTampil = mk?.mkNama ?? item.nama;

    String badgeLabel;
    Color badgeColor;
    if (isOpsional) {
      badgeLabel = 'Opsional';
      badgeColor = Colors.grey;
    } else if (item.selesai) {
      badgeLabel = 'Selesai';
      badgeColor = const Color(0xFF1F9254);
    } else {
      badgeLabel = 'Belum Diambil';
      badgeColor = const Color(0xFFE0A400);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: const Color(0xFFEDEBFF),
            child: Text('$nomor',
                style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6A5AE0),
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(namaTampil,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                if (mk != null)
                  Text(
                    'Sem.${mk.mkSemester} • ${mk.mkSks} SKS${mk.mkSegment.isNotEmpty ? ' • sgmt:${mk.mkSegment}' : ''}',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  )
                else
                  Text('Data MK tidak ditemukan',
                      style: TextStyle(fontSize: 11, color: Colors.red[300])),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8)),
            child: Text(badgeLabel,
                style: TextStyle(
                    fontSize: 10.5,
                    color: badgeColor,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2))
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HomeScreen(),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1F9254),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('selesai'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const KarirToMkSelectScreen()),
                ),
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                child: const Text('Ganti Target Profesi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
