import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../category/category_list_page.dart' show judulKategori;
import '../core/load_status.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/animations.dart' as ha;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import 'plan_format.dart';
import 'plan_view_model.dart';

const _urutan = [
  Kategori.wisata,
  Kategori.kuliner,
  Kategori.event,
  Kategori.penginapan,
];

String _cap(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

class PlanFormPage extends StatefulWidget {
  const PlanFormPage({super.key});

  @override
  State<PlanFormPage> createState() => _PlanFormPageState();
}

class _PlanFormPageState extends State<PlanFormPage> {
  final _anggaran = TextEditingController();

  @override
  void initState() {
    super.initState();
    final vm = context.read<PlanViewModel>();
    if (vm.anggaran > 0) _anggaran.text = '${vm.anggaran}';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) vm.segarkanJikaLama();
    });
  }

  @override
  void dispose() {
    _anggaran.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal(PlanViewModel vm) async {
    final n = DateTime.now();
    final hariIni = DateTime(n.year, n.month, n.day);
    final d = await showDatePicker(
      context: context,
      initialDate: vm.mulai.isBefore(hariIni) ? hariIni : vm.mulai,
      firstDate: hariIni,
      lastDate: DateTime(hariIni.year + 2, hariIni.month, hariIni.day),
    );
    if (d != null) vm.setMulai(d);
  }

  void _susun(PlanViewModel vm) {
    if (vm.susun()) context.push('/rencana/hasil');
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlanViewModel>();
    final pulang = DateTime(
      vm.mulai.year,
      vm.mulai.month,
      vm.mulai.day + vm.durasi - 1,
    );

    final siap = vm.status == LoadStatus.ready && vm.kategori.isNotEmpty;
    final label = vm.status == LoadStatus.loading
        ? 'Memuat data…'
        : vm.kategori.isEmpty
            ? 'Pilih minimal satu jenis'
            : 'Susun Rencana';

    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: h.AppColors.warmIvory,
        foregroundColor: h.AppColors.darkGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Susun Rencana',
          style: h.AppTheme.serif(
            size: 20,
            color: h.AppColors.darkGreen,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Rencana tersimpan',
            icon: const Icon(Icons.bookmarks_outlined),
            color: h.AppColors.darkGreen,
            onPressed: () => context.push('/rencana/tersimpan'),
          ),
        ],
      ),
      body: Column(
        children: [
          const hm.PucukRebungBorder(
            height: 5,
            flip: true,
            innerColor: h.AppColors.warmIvory,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              children: [
                if (vm.pilihan.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: hc.HeritageCard(
                      enterIndex: 0,
                      color: h.AppColors.darkGreen,
                      borderColor: h.AppColors.antiqueGold,
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.luggage,
                                color: h.AppColors.lightGold,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${vm.pilihan.length} tempat pilihanmu dijadwalkan lebih dulu',
                                  style: h.AppTheme.sans(
                                    size: 12.5,
                                    weight: FontWeight.w600,
                                    color: h.AppColors.warmIvory,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: vm.kosongkanPilihan,
                                style: TextButton.styleFrom(
                                  foregroundColor: h.AppColors.lightGold,
                                  textStyle: h.AppTheme.sans(
                                    size: 12.5,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                child: const Text('Kosongkan'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final it in vm.pilihan.values)
                                InputChip(
                                  label: Text(
                                    it.nama,
                                    style: h.AppTheme.sans(
                                      size: 11.5,
                                      weight: FontWeight.w600,
                                      color: h.AppColors.darkGreen,
                                    ),
                                  ),
                                  backgroundColor: h.AppColors.warmIvory,
                                  deleteIconColor: h.AppColors.danger,
                                  onDeleted: () =>
                                      vm.hapusDariRencana(it.id),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const _SectionLabel('Tanggal berangkat'),
                ha.FadeSlideIn(
                  child: InkWell(
                    onTap: () => _pilihTanggal(vm),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: h.AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: h.AppColors.ivoryBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: h.AppColors.softEmerald,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.calendar_month_rounded,
                              color: h.AppColors.emerald,
                            ),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Keberangkatan',
                                  style: h.AppTheme.sans(
                                    size: 11,
                                    color: h.AppColors.muted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tanggalLengkap(vm.mulai),
                                  style: h.AppTheme.sans(
                                    size: 14,
                                    weight: FontWeight.w800,
                                    color: h.AppColors.darkGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.edit_calendar_rounded,
                            color: h.AppColors.antiqueGold,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const _SectionLabel('Durasi perjalanan'),
                ha.FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: h.AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: h.AppColors.ivoryBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Lama perjalanan',
                              style: h.AppTheme.sans(
                                size: 13,
                                weight: FontWeight.w700,
                                color: h.AppColors.darkGreen,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${vm.durasi} Hari',
                              style: h.AppTheme.sans(
                                size: 14,
                                weight: FontWeight.w800,
                                color: h.AppColors.emerald,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            IconButton.outlined(
                              tooltip: 'Kurangi hari',
                              onPressed: vm.durasi > 1
                                  ? () => vm.setDurasi(vm.durasi - 1)
                                  : null,
                              icon: const Icon(Icons.remove),
                              style: IconButton.styleFrom(
                                foregroundColor: h.AppColors.darkGreen,
                                side: const BorderSide(
                                  color: h.AppColors.ivoryBorder,
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                '${vm.durasi} hari',
                                style: h.AppTheme.serif(
                                  size: 18,
                                  color: h.AppColors.darkGreen,
                                ),
                              ),
                            ),
                            IconButton.outlined(
                              tooltip: 'Tambah hari',
                              onPressed: vm.durasi < 14
                                  ? () => vm.setDurasi(vm.durasi + 1)
                                  : null,
                              icon: const Icon(Icons.add),
                              style: IconButton.styleFrom(
                                foregroundColor: h.AppColors.darkGreen,
                                side: const BorderSide(
                                  color: h.AppColors.ivoryBorder,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Pulang ${tanggalLengkap(pulang)}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: h.AppTheme.sans(
                                  size: 11.5,
                                  color: h.AppColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const _SectionLabel('Anggaran'),
                ha.FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: h.AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: h.AppColors.ivoryBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Batas maksimal anggaran',
                          style: h.AppTheme.sans(
                            size: 11,
                            color: h.AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _anggaran,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (v) =>
                              vm.setAnggaran(int.tryParse(v) ?? 0),
                          style: h.AppTheme.serif(
                            size: 22,
                            color: h.AppColors.emerald,
                          ),
                          decoration: InputDecoration(
                            prefixText: 'Rp ',
                            prefixStyle: h.AppTheme.serif(
                              size: 22,
                              color: h.AppColors.emerald,
                            ),
                            hintText: '0',
                            hintStyle: h.AppTheme.serif(
                              size: 22,
                              color: h.AppColors.muted,
                            ),
                            helperText:
                                'Kosongkan atau isi 0 untuk tanpa batas',
                            helperStyle: h.AppTheme.sans(
                              size: 11,
                              color: h.AppColors.muted,
                            ),
                            filled: false,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const _SectionLabel('Sertakan'),
                ha.FadeSlideIn(
                  delay: const Duration(milliseconds: 160),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in _urutan)
                        _HeritageChip(
                          label: judulKategori(k),
                          selected: vm.kategori.contains(k),
                          onTap: () => vm.toggleKategori(k),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Matikan Penginapan kalau kamu sudah punya tempat menginap atau tinggal di sini.',
                    style: h.AppTheme.sans(
                      size: 11.5,
                      color: h.AppColors.muted,
                      height: 1.4,
                    ),
                  ),
                ),
                if (vm.kategori.contains(Kategori.wisata) &&
                    vm.tagWisata.isNotEmpty) ...[
                  const _SectionLabel('Minat wisata'),
                  ha.FadeSlideIn(
                    delay: const Duration(milliseconds: 200),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in vm.tagWisata)
                          _HeritageChip(
                            label: _cap(t),
                            selected: vm.minat.contains(t),
                            onTap: () => vm.toggleMinat(t),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Kosongkan untuk semua wisata.',
                      style: h.AppTheme.sans(
                        size: 11.5,
                        color: h.AppColors.muted,
                      ),
                    ),
                  ),
                ],
                if (vm.status == LoadStatus.error)
                  Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: hc.HeritageCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: h.AppColors.danger,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text('Gagal memuat data tempat.'),
                          ),
                          TextButton(
                            onPressed: vm.muatData,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (vm.status == LoadStatus.empty)
                  Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: Text(
                      'Belum ada data tempat untuk disusun.',
                      style: h.AppTheme.sans(
                        size: 12.5,
                        color: h.AppColors.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Material(
            elevation: 3,
            color: h.AppColors.white,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: hc.GoldButton(
                    label: label,
                    icon: Icons.auto_awesome_rounded,
                    onPressed: siap ? () => _susun(vm) : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [h.AppColors.lightGold, h.AppColors.antiqueGold],
              ),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: h.AppTheme.serif(
              size: 16,
              color: h.AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeritageChip extends StatelessWidget {
  const _HeritageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? h.AppColors.emerald : h.AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? h.AppColors.antiqueGold
                : h.AppColors.ivoryBorder,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Text(
          label,
          style: h.AppTheme.sans(
            size: 12,
            weight: FontWeight.w600,
            color: selected
                ? h.AppColors.warmIvory
                : h.AppColors.darkGreen,
          ),
        ),
      ),
    );
  }
}