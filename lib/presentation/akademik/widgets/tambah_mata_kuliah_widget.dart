import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/app/theme/app_colors.dart';
import 'package:karirku/data/models/akademik/mata_kuliah_model.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_bloc.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_event.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_state.dart';

class TambahMataKuliahWidget extends StatefulWidget {
  const TambahMataKuliahWidget({super.key});

  @override
  State<TambahMataKuliahWidget> createState() => _TambahMataKuliahWidgetState();
}

class _TambahMataKuliahWidgetState extends State<TambahMataKuliahWidget> {
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _showDropdown = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AkademikBloc, AkademikState>(
      builder: (context, state) {
        if (state is! AkademikLoaded) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        _showDropdown ? AppColors.primary : AppColors.divider,
                    width: _showDropdown ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Icon(
                      Icons.add_circle_outline_rounded,
                      color: _showDropdown
                          ? AppColors.primary
                          : AppColors.textHint,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        focusNode: _focus,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          hintText: '+ Tambah Mata Kuliah',
                          hintStyle: TextStyle(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                        onChanged: (val) {
                          setState(() => _showDropdown = val.isNotEmpty);
                          context
                              .read<AkademikBloc>()
                              .add(SearchMataKuliahEvent(keyword: val));
                        },
                        onTap: () {
                          if (_ctrl.text.isNotEmpty) {
                            setState(() => _showDropdown = true);
                          }
                        },
                      ),
                    ),
                    if (_ctrl.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _ctrl.clear();
                          setState(() => _showDropdown = false);
                          context
                              .read<AkademikBloc>()
                              .add(const SearchMataKuliahEvent(keyword: ''));
                          _focus.unfocus();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(Icons.close,
                              size: 18, color: AppColors.textHint),
                        ),
                      ),
                  ],
                ),
              ),

              // Dropdown hasil pencarian
              if (_showDropdown && state.hasilPencarian.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: state.hasilPencarian.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: AppColors.divider,
                        ),
                        itemBuilder: (ctx, i) {
                          final mk = state.hasilPencarian[i];
                          return _MataKuliahSearchItem(
                            mk: mk,
                            onTap: () {
                              context.read<AkademikBloc>().add(
                                    TambahMataKuliahEvent(mataKuliah: mk),
                                  );
                              _ctrl.clear();
                              setState(() => _showDropdown = false);
                              _focus.unfocus();
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),

              // Kosong tapi keyword ada
              if (_showDropdown &&
                  state.hasilPencarian.isEmpty &&
                  state.keyword.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_off_rounded,
                          color: AppColors.textHint, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Mata kuliah "${state.keyword}" tidak ditemukan',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MataKuliahSearchItem extends StatelessWidget {
  final MataKuliahModel mk;
  final VoidCallback onTap;

  const _MataKuliahSearchItem({required this.mk, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.book_outlined,
                  color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mk.nama,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${mk.kode}  •  ${mk.sks} SKS  •  ${mk.kategori}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.add_rounded, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
