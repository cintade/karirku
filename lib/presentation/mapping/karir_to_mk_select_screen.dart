import 'package:flutter/material.dart';
import 'package:karirku/data/models/mapping/karir_model.dart';
import 'package:karirku/core/services/mapping_service.dart';
import 'karir_to_mk_result_screen.dart';

class KarirToMkSelectScreen extends StatefulWidget {
  const KarirToMkSelectScreen({super.key});

  @override
  State<KarirToMkSelectScreen> createState() => _KarirToMkSelectScreenState();
}

class _KarirToMkSelectScreenState extends State<KarirToMkSelectScreen> {
  final MappingService _service = MappingService();
  late Future<List<Karir>> _future;
  String? _selectedKarirId;

  @override
  void initState() {
    super.initState();
    _future = _service.getAllKarir();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FB),
      body: FutureBuilder<List<Karir>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF6A5AE0)));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }
          final list = snapshot.data ?? [];
          _selectedKarirId ??= list.isNotEmpty ? list.first.karirId : null;
          final selected =
              list.where((k) => k.karirId == _selectedKarirId).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header polos ─────────────────────────────────────────
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_rounded,
                            color: Color(0xFF1A1A2E), size: 18),
                      ),
                      const Text(
                        'Karir → MK',
                        style: TextStyle(
                          color: Color(0xFF1A1A2E),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Info card hijau muda ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF9F1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Pilih profesi yang kamu tuju. Sistem akan menampilkan '
                    'daftar MK pendukung beserta bobot prioritas dan status '
                    'pencapaianmu.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF2D6A4F),
                      height: 1.5,
                    ),
                  ),
                ),
              ),

              // ── Label section ─────────────────────────────────────────
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Text(
                  'PILIH PROFESI TARGET',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF9E9E9E),
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              // ── List karir ────────────────────────────────────────────
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Text('Belum ada data karir',
                            style: TextStyle(color: Colors.grey[600])))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _buildKarirRow(list[i]),
                      ),
              ),

              // ── Tombol bawah ──────────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: selected.isEmpty
                              ? null
                              : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => KarirToMkResultScreen(
                                        karir: selected.first,
                                        mkSudahDiambil: const [],
                                      ),
                                    ),
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6A5AE0),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFFD0CAFF),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Lihat MK Pendukung →',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── CARD KARIR ────────────────────────────────────────────────────────────
  Widget _buildKarirRow(Karir karir) {
    final bool isSelected = karir.karirId == _selectedKarirId;

    return GestureDetector(
      onTap: () => setState(() => _selectedKarirId = karir.karirId),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF6A5AE0) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFF6A5AE0).withOpacity(0.12)
                  : Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Emoji dalam lingkaran
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFEEEAFF)
                    : const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(karir.emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),

            // Nama + skill
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    karir.nama,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: isSelected
                          ? const Color(0xFF6A5AE0)
                          : const Color(0xFF1A1A2E),
                    ),
                  ),
                  if (karir.skillUtama.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      karir.skillUtama.take(3).join(' · '),
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                    if (isSelected) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: karir.skillUtama.take(3).map((s) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEEAFF),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              s,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF6A5AE0),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ],
              ),
            ),

            // Checkmark
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isSelected ? const Color(0xFF6A5AE0) : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF6A5AE0)
                      : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
