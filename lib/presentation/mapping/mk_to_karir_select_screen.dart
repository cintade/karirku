import 'package:flutter/material.dart';
import 'package:karirku/data/models/mapping/mata_kuliah_model.dart';
import 'package:karirku/core/services/mapping_service.dart';
import 'mk_to_karir_result_screen.dart';

/// Layar "MK → Karir": pilih mata kuliah yang sudah diambil, dikelompokkan
/// per rentang semester (Pondasi/Inti/Lanjutan), lalu hitung rekomendasi
/// profesi paling relevan.
class MkToKarirSelectScreen extends StatefulWidget {
  const MkToKarirSelectScreen({super.key});

  @override
  State<MkToKarirSelectScreen> createState() => _MkToKarirSelectScreenState();
}

class _MkToKarirSelectScreenState extends State<MkToKarirSelectScreen> {
  final MappingService _service = MappingService();
  late Future<List<MataKuliah>> _future;
  final Set<String> _selected = {}; // berisi mk_nama yang dipilih

  @override
  void initState() {
    super.initState();
    _future = _service.getAllMataKuliah();
  }

  // Label kelompok semester. Sesuaikan rentangnya kalau struktur
  // semester project kamu berbeda (mis. kalau kuliah sampai semester 8).
  String _groupLabel(int semester) {
    if (semester <= 2) return 'SEMESTER 1-2 — PONDASI';
    if (semester <= 4) return 'SEMESTER 3-4 — INTI';
    return 'SEMESTER 5-6 — LANJUTAN';
  }

  Color _groupColor(int semester) {
    if (semester <= 2) return const Color(0xFF1F9254); // hijau
    if (semester <= 4) return const Color(0xFF6A5AE0); // ungu
    return const Color(0xFF2F80ED); // biru
  }

  Map<String, List<MataKuliah>> _groupBySemester(List<MataKuliah> list) {
    final sorted = [...list]
      ..sort((a, b) => a.mkSemester.compareTo(b.mkSemester));
    final grouped = <String, List<MataKuliah>>{};
    for (final mk in sorted) {
      final label = _groupLabel(mk.mkSemester);
      grouped.putIfAbsent(label, () => []).add(mk);
    }
    return grouped;
  }

  void _toggle(String mkNama) {
    setState(() {
      if (_selected.contains(mkNama)) {
        _selected.remove(mkNama);
      } else {
        _selected.add(mkNama);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      appBar: AppBar(
        title: const Text('MK → Karir'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<List<MataKuliah>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }
          final allMk = snapshot.data ?? [];
          final grouped = _groupBySemester(allMk);
          final selectedMk =
              allMk.where((mk) => _selected.contains(mk.mkNama)).toList();
          final totalSks = selectedMk.fold<int>(0, (sum, mk) => sum + mk.mkSks);
          final totalSegment =
              selectedMk.map((mk) => mk.mkSegment).toSet().length;

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEBFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Pilih mata kuliah yang sudah kamu ambil. Sistem akan menghitung profesi paling relevan.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF4B3FB0)),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: grouped.entries.map((entry) {
                    final color = _groupColor(entry.value.first.mkSemester);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[500],
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: entry.value.map((mk) {
                              final isSelected = _selected.contains(mk.mkNama);
                              return GestureDetector(
                                onTap: () => _toggle(mk.mkNama),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? color : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: isSelected
                                            ? color
                                            : Colors.grey.shade300),
                                  ),
                                  child: Text(
                                    '${mk.mkNama} ${mk.mkSks} sks',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.black87,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              Container(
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _summaryItem('${selectedMk.length}', 'MK Dipilih'),
                          _summaryItem('$totalSks', 'Total SKS'),
                          _summaryItem('$totalSegment', 'Segment'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: selectedMk.isEmpty
                              ? null
                              : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => MkToKarirResultScreen(
                                          mkDipilih: selectedMk),
                                    ),
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6A5AE0),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Selanjutnya →'),
                        ),
                      ),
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

  Widget _summaryItem(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF6A5AE0))),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
      ],
    );
  }
}
