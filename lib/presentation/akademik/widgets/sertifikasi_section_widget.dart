// ============================================================
// SERTIFIKASI SECTION WIDGET (BARU)
// ============================================================
// 5 card statis (bukan search-dropdown seperti MK, karena skemanya
// fixed & tidak dari katalog Firestore). Section ini OPSIONAL —
// diberi label kecil di header agar user tahu tidak wajib diisi.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/data/models/akademik/Sertifikasi_model.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_bloc.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_event.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_state.dart';

class SertifikasiSectionWidget extends StatelessWidget {
  const SertifikasiSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AkademikBloc, AkademikState>(
      builder: (context, state) {
        if (state is! AkademikLoaded) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Sertifikat Uji Kompetensi',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Opsional',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHint,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Isi kalau kamu sudah pernah mengikuti uji kompetensi. Boleh dilewati.',
                style: TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
              const SizedBox(height: 10),
              ...SkemaSertifikasi.values.map((skema) {
                final entri = state.sertifikasiUntuk(skema);
                return _SertifikasiCard(skema: skema, entri: entri);
              }),

              // BARU: section TOEFL — terpisah dari 5 skema uji kompetensi
              // karena bukan skema kompetensi teknis, dan datanya tunggal
              // (bukan berulang seperti sertifikasi).
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'TOEFL',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Opsional',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHint,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Isi kalau kamu punya skor TOEFL. Boleh dilewati.',
                style: TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
              const SizedBox(height: 10),
              _ToeflCard(data: state.toeflData),
            ],
          ),
        );
      },
    );
  }
}

class _SertifikasiCard extends StatelessWidget {
  final SkemaSertifikasi skema;
  final SertifikasiDiambilModel? entri; // null = belum diisi

  const _SertifikasiCard({required this.skema, required this.entri});

  @override
  Widget build(BuildContext context) {
    final status = entri?.status;
    final warna = _warnaStatus(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: warna.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.verified_outlined, color: warna, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entri?.labelTampilan ?? skema.label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (entri?.status == StatusSertifikasi.lulus &&
                    entri?.tanggalUji != null)
                  Text(
                    'Lulus • ${DateFormat('dd MMM yyyy').format(entri!.tanggalUji!)}',
                    style: TextStyle(fontSize: 11, color: warna),
                  ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _showStatusPicker(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: warna.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: warna.withOpacity(0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    status?.label ?? 'Belum Diisi',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: warna,
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down_rounded,
                      size: 14, color: warna),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _warnaStatus(StatusSertifikasi? s) {
    switch (s) {
      case StatusSertifikasi.lulus:
        return const Color(0xFF10B981);
      case StatusSertifikasi.tidakLulus:
        return const Color(0xFFEF4444);
      case StatusSertifikasi.belumUji:
      case null:
        return AppColors.textHint;
    }
  }

  void _showStatusPicker(BuildContext context) {
    // PENTING: showModalBottomSheet menaruh route barunya di Overlay,
    // yang levelnya di ATAS tree tempat AkademikScreen (dan BlocProvider
    // di dalamnya) berada — bukan di BAWAHNYA. Jadi context di dalam
    // builder TIDAK otomatis punya akses ke BlocProvider<AkademikBloc>
    // dari halaman pemanggil, walaupun keliatannya "masih di halaman yang
    // sama". Makanya bloc-nya harus di-ambil di sini (di context yang
    // MASIH valid) lalu disediakan ulang lewat BlocProvider.value di
    // dalam builder.
    final akademikBloc = context.read<AkademikBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: akademikBloc,
        child: _StatusPickerSheet(
          skema: skema,
          entriSaatIni: entri,
        ),
      ),
    );
  }
}

class _StatusPickerSheet extends StatefulWidget {
  final SkemaSertifikasi skema;
  final SertifikasiDiambilModel? entriSaatIni;

  const _StatusPickerSheet({required this.skema, required this.entriSaatIni});

  @override
  State<_StatusPickerSheet> createState() => _StatusPickerSheetState();
}

class _StatusPickerSheetState extends State<_StatusPickerSheet> {
  late StatusSertifikasi _status;
  DateTime? _tanggal;
  final _noCtrl = TextEditingController();
  // BARU: nama skema versi bebas, hanya dipakai kalau skema == lainnya
  final _namaLainnyaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _status = widget.entriSaatIni?.status ?? StatusSertifikasi.belumUji;
    _tanggal = widget.entriSaatIni?.tanggalUji;
    _noCtrl.text = widget.entriSaatIni?.noSertifikat ?? '';
    _namaLainnyaCtrl.text = widget.entriSaatIni?.namaSkemaLainnya ?? '';
  }

  @override
  void dispose() {
    _noCtrl.dispose();
    _namaLainnyaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.skema == SkemaSertifikasi.lainnya
                ? 'Sertifikasi Lainnya'
                : widget.skema.label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Data ini opsional. Kamu bisa lewati atau isi belakangan.',
            style: TextStyle(fontSize: 11, color: AppColors.textHint),
          ),

          // BARU: field nama skema bebas, hanya muncul untuk skema "Lainnya"
          if (widget.skema == SkemaSertifikasi.lainnya) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _namaLainnyaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama sertifikasi/skema',
                hintText: 'mis. Cyber Security Specialist',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Pilihan status
          Wrap(
            spacing: 8,
            children: StatusSertifikasi.values.map((s) {
              final selected = s == _status;
              return ChoiceChip(
                label: Text(s.label),
                selected: selected,
                onSelected: (_) => setState(() => _status = s),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                backgroundColor: AppColors.primaryLight,
              );
            }).toList(),
          ),

          // Field tambahan kalau Lulus (opsional, tidak wajib)
          if (_status == StatusSertifikasi.lulus) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _tanggal ?? now,
                  firstDate: DateTime(now.year - 5),
                  lastDate: now,
                );
                if (picked != null) setState(() => _tanggal = picked);
              },
              icon: const Icon(Icons.calendar_today_rounded, size: 16),
              label: Text(
                _tanggal == null
                    ? 'Tanggal Uji (opsional)'
                    : DateFormat('dd MMM yyyy').format(_tanggal!),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _noCtrl,
              decoration: const InputDecoration(
                labelText: 'No. Sertifikat (opsional)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],

          const SizedBox(height: 20),
          Row(
            children: [
              if (widget.entriSaatIni != null)
                TextButton(
                  onPressed: () {
                    context.read<AkademikBloc>().add(
                          HapusSertifikasiEvent(skema: widget.skema),
                        );
                    Navigator.pop(context);
                  },
                  child: const Text('Reset',
                      style: TextStyle(color: AppColors.error)),
                ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  context.read<AkademikBloc>().add(
                        UpdateSertifikasiEvent(
                          skema: widget.skema,
                          status: _status,
                          tanggalUji: _status == StatusSertifikasi.lulus
                              ? _tanggal
                              : null,
                          noSertifikat: _status == StatusSertifikasi.lulus &&
                                  _noCtrl.text.trim().isNotEmpty
                              ? _noCtrl.text.trim()
                              : null,
                          // BARU: kirim nama bebas hanya untuk skema "Lainnya"
                          namaSkemaLainnya:
                              widget.skema == SkemaSertifikasi.lainnya &&
                                      _namaLainnyaCtrl.text.trim().isNotEmpty
                                  ? _namaLainnyaCtrl.text.trim()
                                  : null,
                        ),
                      );
                  Navigator.pop(context);
                },
                child: const Text('Simpan',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// BARU: Card TOEFL — tampilan mirip _SertifikasiCard tapi datanya
// tunggal (bukan per-skema), jadi tidak di-loop.
// ─────────────────────────────────────────────
class _ToeflCard extends StatelessWidget {
  final ToeflDataModel? data;

  const _ToeflCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final warna = data != null ? const Color(0xFF10B981) : AppColors.textHint;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: warna.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.language_rounded, color: warna, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TOEFL',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (data != null)
                  Text(
                    '${data!.jenisTes?.label ?? "TOEFL"} — Skor ${data!.skor}'
                    '${data!.tanggalTes != null ? " • ${DateFormat('dd MMM yyyy').format(data!.tanggalTes!)}" : ""}',
                    style: TextStyle(fontSize: 11, color: warna),
                  ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _showToeflPicker(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: warna.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: warna.withOpacity(0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data != null ? 'Skor ${data!.skor}' : 'Belum Diisi',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: warna,
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down_rounded,
                      size: 14, color: warna),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showToeflPicker(BuildContext context) {
    // Sama seperti _SertifikasiCard: bloc harus di-suntik ulang lewat
    // BlocProvider.value karena showModalBottomSheet ada di Overlay,
    // bukan di bawah BlocProvider halaman pemanggil.
    final akademikBloc = context.read<AkademikBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: akademikBloc,
        child: _ToeflPickerSheet(dataSaatIni: data),
      ),
    );
  }
}

class _ToeflPickerSheet extends StatefulWidget {
  final ToeflDataModel? dataSaatIni;
  const _ToeflPickerSheet({required this.dataSaatIni});

  @override
  State<_ToeflPickerSheet> createState() => _ToeflPickerSheetState();
}

class _ToeflPickerSheetState extends State<_ToeflPickerSheet> {
  final _skorCtrl = TextEditingController();
  JenisTesToefl? _jenisTes;
  DateTime? _tanggal;

  @override
  void initState() {
    super.initState();
    final d = widget.dataSaatIni;
    if (d != null) {
      _skorCtrl.text = d.skor.toString();
      _jenisTes = d.jenisTes;
      _tanggal = d.tanggalTes;
    }
  }

  @override
  void dispose() {
    _skorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'TOEFL',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Data ini opsional. Kamu bisa lewati atau isi belakangan.',
            style: TextStyle(fontSize: 11, color: AppColors.textHint),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _skorCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Skor TOEFL',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: JenisTesToefl.values.map((j) {
              final selected = j == _jenisTes;
              return ChoiceChip(
                label: Text(j.label),
                selected: selected,
                onSelected: (_) => setState(
                  () =>
                      _jenisTes = selected ? null : j, // tap lagi = batal pilih
                ),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                backgroundColor: AppColors.primaryLight,
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: _tanggal ?? now,
                firstDate: DateTime(now.year - 5),
                lastDate: now,
              );
              if (picked != null) setState(() => _tanggal = picked);
            },
            icon: const Icon(Icons.calendar_today_rounded, size: 16),
            label: Text(
              _tanggal == null
                  ? 'Tanggal Tes (opsional)'
                  : DateFormat('dd MMM yyyy').format(_tanggal!),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              if (widget.dataSaatIni != null)
                TextButton(
                  onPressed: () {
                    context.read<AkademikBloc>().add(const HapusToeflEvent());
                    Navigator.pop(context);
                  },
                  child: const Text('Reset',
                      style: TextStyle(color: AppColors.error)),
                ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  final skor = int.tryParse(_skorCtrl.text.trim());
                  if (skor == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Isi skor TOEFL dengan angka yang valid')),
                    );
                    return;
                  }
                  context.read<AkademikBloc>().add(
                        UpdateToeflEvent(
                          skor: skor,
                          jenisTes: _jenisTes,
                          tanggalTes: _tanggal,
                        ),
                      );
                  Navigator.pop(context);
                },
                child: const Text('Simpan',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
