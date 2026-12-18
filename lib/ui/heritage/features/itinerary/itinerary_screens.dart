import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/animations.dart';
import '../../shared/common.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  int _tab = 0;

  DateTime _mulai = DateTime.now().add(const Duration(days: 2));
  int _durasi = 2;
  double _anggaran = 1500000;

  final Set<Kategori> _kategori = <Kategori>{
    Kategori.wisata,
    Kategori.kuliner,
    Kategori.penginapan,
    Kategori.event,
  };

  final Set<String> _minat = <String>{'Sejarah', 'Kuliner'};

  String _prioritas = 'Seimbang';

  static const List<String> _opsiMinat = [
    'Sejarah',
    'Bahari',
    'Pantai',
    'Kuliner',
    'Budaya',
    'Keluarga',
    'Foto',
    'Resort',
  ];

  static const List<String> _opsiPrioritas = [
    'Hemat',
    'Seimbang',
    'Santai',
  ];

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _mulai,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() => _mulai = picked);
    }
  }

  void _generate() {
    if (_kategori.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu kategori perjalanan.'),
        ),
      );
      return;
    }

    final Plan plan = context.read<PinangMateStore>().generatePlan(
          PlanInput(
            mulai: _mulai,
            durasi: _durasi,
            anggaran: _anggaran.round(),
            kategori: _kategori.toList(),
            minat: _minat.toList(),
            prioritas: _prioritas,
          ),
        );

    context.push('/plan/${plan.id}');
  }

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        title: const Text('Rencana Perjalanan'),
        centerTitle: false,
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.ivoryBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegBtn(
                      label: 'Buat Rencana',
                      active: _tab == 0,
                      onTap: () => setState(() => _tab = 0),
                    ),
                  ),
                  Expanded(
                    child: _SegBtn(
                      label: 'Tersimpan (${store.plans.length})',
                      active: _tab == 1,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(_tab == 0 ? -0.06 : 0.06, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: _tab == 0 ? _buildBuilder() : _buildSavedList(store),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HALAMAN PENYUSUN RENCANA
  // ============================================================

  Widget _buildBuilder() {
    return ListView(
      key: const ValueKey('builder'),
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
      children: [
        // HEADER UTAMA
        FadeSlideIn(
          child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          decoration: BoxDecoration(
            color: AppColors.darkGreen,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppColors.antiqueGold,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.explore_rounded,
                    color: AppColors.lightGold,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'JELAJAHI KEPULAUAN RIAU',
                    style: AppTheme.sans(
                      size: 10,
                      weight: FontWeight.w800,
                      color: AppColors.lightGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Perjalanan indah,\ndimulai dari sini.',
                style: AppTheme.serif(
                  size: 25,
                  color: AppColors.warmIvory,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Atur perjalananmu dan temukan pengalaman terbaik di Bumi Melayu.',
                style: AppTheme.sans(
                  size: 12.5,
                  color: AppColors.warmIvory,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        ),

        const SizedBox(height: 27),

        // BAGIAN 01: WAKTU
        _plannerHeading(
          '01',
          'Waktu perjalanan',
          'Kapan kamu ingin berlibur?',
        ),

        const SizedBox(height: 13),

        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.ivoryBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.softEmerald,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.calendar_month_rounded,
                    color: AppColors.emerald,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tanggal keberangkatan',
                        style: AppTheme.sans(
                          size: 11,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatTanggal(_mulai),
                        style: AppTheme.sans(
                          size: 14,
                          weight: FontWeight.w800,
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.edit_calendar_rounded,
                  color: AppColors.antiqueGold,
                  size: 20,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 13),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.ivoryBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Lama perjalanan',
                    style: AppTheme.sans(
                      size: 13,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$_durasi Hari',
                    style: AppTheme.sans(
                      size: 14,
                      weight: FontWeight.w800,
                      color: AppColors.emerald,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _durasi.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                activeColor: AppColors.emerald,
                onChanged: (v) {
                  setState(() => _durasi = v.round());
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '1 hari',
                    style: AppTheme.sans(
                      size: 10,
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    _durasi > 1
                        ? '$_durasi hari · ${_durasi - 1} malam'
                        : 'Tanpa menginap',
                    style: AppTheme.sans(
                      size: 10,
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    '5 hari',
                    style: AppTheme.sans(
                      size: 10,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 27),

        // BAGIAN 02: ANGGARAN
        _plannerHeading(
          '02',
          'Anggaran perjalanan',
          'Sesuaikan dengan isi kantongmu.',
        ),

        const SizedBox(height: 13),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.ivoryBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Batas maksimal anggaran',
                style: AppTheme.sans(
                  size: 11,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                formatRupiah(_anggaran.round()),
                style: AppTheme.serif(
                  size: 25,
                  color: AppColors.emerald,
                ),
              ),
              Slider(
                value: _anggaran,
                min: 300000,
                max: 5000000,
                divisions: 47,
                activeColor: AppColors.antiqueGold,
                onChanged: (v) {
                  setState(() => _anggaran = v);
                },
              ),
              const Divider(color: AppColors.ivoryBorder),
              const SizedBox(height: 8),
              Text(
                'Pilihan cepat',
                style: AppTheme.sans(
                  size: 11,
                  weight: FontWeight.w700,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [500000, 1200000, 2500000, 4000000].map((preset) {
                  final bool selected = _anggaran.round() == preset;

                  return ChoiceChip(
                    label: Text(formatRupiah(preset)),
                    selected: selected,
                    selectedColor: AppColors.softEmerald,
                    onSelected: (_) {
                      setState(() {
                        _anggaran = preset.toDouble();
                      });
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 27),

        // BAGIAN 03: GAYA LIBURAN
        _plannerHeading(
          '03',
          'Gaya liburanmu',
          'Pilih pengalaman yang kamu sukai.',
        ),

        const SizedBox(height: 13),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.ivoryBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kategori tujuan',
                style: AppTheme.sans(
                  size: 13,
                  weight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 11),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Kategori.values.map((k) {
                  final bool selected = _kategori.contains(k);

                  return FilterChip(
                    selected: selected,
                    label: Text(k.label),
                    avatar: Icon(
                      k.icon,
                      size: 16,
                      color: selected ? AppColors.emerald : AppColors.muted,
                    ),
                    selectedColor: AppColors.softEmerald,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _kategori.add(k);
                        } else {
                          _kategori.remove(k);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              const Divider(color: AppColors.ivoryBorder),
              const SizedBox(height: 16),
              Text(
                'Minat wisata',
                style: AppTheme.sans(
                  size: 13,
                  weight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 11),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _opsiMinat.map((m) {
                  final bool selected = _minat.contains(m);

                  return FilterChip(
                    selected: selected,
                    label: Text(m),
                    selectedColor: AppColors.softEmerald,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _minat.add(m);
                        } else {
                          _minat.remove(m);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              const Divider(color: AppColors.ivoryBorder),
              const SizedBox(height: 16),
              Text(
                'Prioritas perjalanan',
                style: AppTheme.sans(
                  size: 13,
                  weight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Seperti apa perjalanan yang kamu inginkan?',
                style: AppTheme.sans(
                  size: 11,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 13),
              Row(
                children: _opsiPrioritas.map((p) {
                  final bool active = _prioritas == p;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: InkWell(
                        onTap: () {
                          setState(() => _prioritas = p);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.darkGreen
                                : AppColors.warmIvory,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: active
                                  ? AppColors.antiqueGold
                                  : AppColors.ivoryBorder,
                            ),
                          ),
                          child: Text(
                            p,
                            textAlign: TextAlign.center,
                            style: AppTheme.sans(
                              size: 11.5,
                              weight: FontWeight.w700,
                              color: active
                                  ? AppColors.warmIvory
                                  : AppColors.darkGreen,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // TOMBOL GENERATE
        ShimmerSweep(
          child: GoldButton(
            label: 'Susun Itinerary Saya',
            icon: Icons.auto_awesome_rounded,
            onPressed: _generate,
          ),
        ),

        const SizedBox(height: 12),

        Center(
          child: Text(
            'Rencana perjalanan dibuat berdasarkan preferensimu.',
            textAlign: TextAlign.center,
            style: AppTheme.sans(
              size: 10.5,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // DAFTAR RENCANA TERSIMPAN
  // ============================================================

  Widget _buildSavedList(PinangMateStore store) {
    if (store.plans.isEmpty) {
      return EmptyStateView(
        icon: Icons.event_note_outlined,
        title: 'Belum ada rencana tersimpan',
        subtitle: 'Susun jadwal perjalanan pertamamu di tab Buat Rencana.',
        actionLabel: 'Buat Rencana',
        onAction: () => setState(() => _tab = 0),
      );
    }

    return ListView.separated(
      key: const ValueKey('saved'),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      itemCount: store.plans.length,
      separatorBuilder: (_, __) => const SizedBox(height: 13),
      itemBuilder: (_, idx) {
        final Plan plan = store.plans[idx];

        return HeritageCard(
          enterIndex: idx,
          onTap: () => context.push('/plan/${plan.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.softEmerald,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.map_outlined,
                      color: AppColors.emerald,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.judul,
                          style: AppTheme.serif(
                            size: 17.5,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Mulai ${formatTanggal(plan.input.mulai)}',
                          style: AppTheme.sans(
                            size: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus rencana',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                      size: 20,
                    ),
                    onPressed: () => store.deletePlan(plan.id),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              const Divider(color: AppColors.ivoryBorder),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: AppColors.antiqueGold,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${plan.hari.length} hari · ${plan.malam} malam',
                    style: AppTheme.sans(
                      size: 11.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatRupiah(plan.totalBiaya),
                    style: AppTheme.sans(
                      size: 13,
                      weight: FontWeight.w800,
                      color: AppColors.emerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Anggaran: ${formatRupiah(plan.input.anggaran)}',
                      style: AppTheme.sans(
                        size: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
                    color: AppColors.antiqueGold,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// KOMPONEN JUDUL BAGIAN
// ============================================================

Widget _plannerHeading(
  String number,
  String title,
  String subtitle,
) {
  return FadeSlideIn(
    offset: const Offset(-18, 0),
    child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.darkGreen,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppColors.antiqueGold),
        ),
        child: Text(
          number,
          style: AppTheme.sans(
            size: 11,
            weight: FontWeight.w800,
            color: AppColors.lightGold,
          ),
        ),
      ),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTheme.serif(
                size: 17,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: AppTheme.sans(
                size: 11,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
  );
}

// ============================================================
// TOMBOL TAB
// ============================================================

class _SegBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SegBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: active ? AppColors.emerald : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTheme.sans(
            size: 13,
            weight: FontWeight.w700,
            color: active ? AppColors.warmIvory : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HALAMAN HASIL ITINERARY
// ============================================================

class PlanResultScreen extends StatelessWidget {
  final String planId;

  const PlanResultScreen({
    super.key,
    required this.planId,
  });

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();
    final Plan? plan = store.getPlanById(planId);

    if (plan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hasil Rencana')),
        body: EmptyStateView(
          icon: Icons.event_busy_rounded,
          title: 'Rencana tidak ditemukan',
          subtitle: 'Mungkin rencana ini sudah dihapus.',
          actionLabel: 'Kembali',
          onAction: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/itinerary');
            }
          },
        ),
      );
    }

    final double ratio = plan.input.anggaran <= 0
        ? 0
        : (plan.totalBiaya / plan.input.anggaran).clamp(0.0, 1.0);

    final bool overBudget = plan.totalBiaya > plan.input.anggaran;

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        title: const Text('Rincian Itinerary'),
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          const SizedBox(height: 14),

          // RINGKASAN ANGGARAN
          HeritageCard(
            enterIndex: 0,
            color: AppColors.darkGreen,
            borderColor: AppColors.antiqueGold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.judul,
                  style: AppTheme.serif(
                    size: 21,
                    color: AppColors.warmIvory,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Mulai ${formatTanggal(plan.input.mulai)} · Prioritas ${plan.input.prioritas}',
                  style: AppTheme.sans(
                    size: 12.5,
                    color: AppColors.paleGold,
                  ),
                ),
                const SizedBox(height: 17),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryStat(
                        label: 'Total Estimasi',
                        value: formatRupiah(plan.totalBiaya),
                      ),
                    ),
                    Expanded(
                      child: _SummaryStat(
                        label: overBudget ? 'Lebih Anggaran' : 'Sisa Anggaran',
                        value: formatRupiah(plan.sisaAnggaran.abs()),
                        highlight: overBudget
                            ? const Color(0xFFFFB4A9)
                            : AppColors.lightGold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: ratio),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 8,
                      backgroundColor: alphaColor(
                        AppColors.warmIvory,
                        0.2,
                      ),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        overBudget
                            ? const Color(0xFFE57373)
                            : AppColors.lightGold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Target anggaran: ${formatRupiah(plan.input.anggaran)}',
                  style: AppTheme.sans(
                    size: 11.5,
                    color: alphaColor(AppColors.warmIvory, 0.8),
                  ),
                ),
              ],
            ),
          ),

          // PENGINAPAN
          if (plan.penginapan != null) ...[
            const SizedBox(height: 15),
            HeritageCard(
              enterIndex: 1,
              onTap: () {
                context.push('/item/${plan.penginapan!.item.id}');
              },
              child: Row(
                children: [
                  AssetImageBox(
                    path: plan.penginapan!.item.foto,
                    width: 68,
                    height: 68,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PENGINAPAN (${plan.malam} MALAM)',
                          style: AppTheme.sans(
                            size: 10.5,
                            weight: FontWeight.w700,
                            color: AppColors.antiqueGold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          plan.penginapan!.item.nama,
                          style: AppTheme.sans(
                            size: 14,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          formatRupiah(plan.biayaPenginapan),
                          style: AppTheme.sans(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color: AppColors.emerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.antiqueGold,
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 23),

          // JADWAL HARIAN
          ...List.generate(plan.hari.length, (dIdx) {
            final PlanDay day = plan.hari[dIdx];

            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title:
                        'Hari ${day.hariKe} · ${formatTanggalHari(day.tanggal)}',
                    actionLabel: formatRupiah(day.totalBiaya),
                    onAction: () {},
                  ),
                  const SizedBox(height: 10),
                  if (day.aktivitas.isEmpty)
                    HeritageCard(
                      child: Text(
                        'Belum ada aktivitas tersisa di hari ini.',
                        style: AppTheme.sans(
                          size: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                    )
                  else
                    ...List.generate(day.aktivitas.length, (eIdx) {
                      final PlanEntry entry = day.aktivitas[eIdx];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: HeritageCard(
                          enterIndex: eIdx,
                          padding: const EdgeInsets.all(12),
                          onTap: () {
                            context.push('/item/${entry.item.id}');
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 65,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.softEmerald,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      entry.waktuMulai,
                                      style: AppTheme.sans(
                                        size: 11.5,
                                        weight: FontWeight.w700,
                                        color: AppColors.darkGreen,
                                      ),
                                    ),
                                    Text(
                                      's/d',
                                      style: AppTheme.sans(
                                        size: 9.5,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    Text(
                                      entry.waktuSelesai,
                                      style: AppTheme.sans(
                                        size: 11,
                                        weight: FontWeight.w600,
                                        color: AppColors.emerald,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.item.nama,
                                      style: AppTheme.sans(
                                        size: 13.5,
                                        weight: FontWeight.w700,
                                        color: AppColors.darkGreen,
                                      ),
                                    ),
                                    if (entry.catatan.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        entry.catatan,
                                        style: AppTheme.sans(
                                          size: 11.5,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 6),
                                    Text(
                                      formatPrice(entry.estimasiBiaya),
                                      style: AppTheme.sans(
                                        size: 12,
                                        weight: FontWeight.w700,
                                        color: AppColors.emerald,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.muted,
                                ),
                                tooltip: 'Hapus dari jadwal',
                                onPressed: () {
                                  store.removePlanEntry(
                                    plan.id,
                                    dIdx,
                                    eIdx,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            );
          }),

          // CATATAN PERJALANAN
          if (plan.catatan.isNotEmpty) ...[
            HeritageCard(
              enterIndex: 2,
              color: AppColors.softEmerald,
              borderColor: alphaColor(AppColors.emerald, 0.25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Catatan Perjalanan',
                    style: AppTheme.serif(size: 16.5),
                  ),
                  const SizedBox(height: 10),
                  ...plan.catatan.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '• ',
                            style: TextStyle(
                              color: AppColors.emerald,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              c,
                              style: AppTheme.sans(
                                size: 12.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================================
// STATISTIK RINGKASAN
// ============================================================

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  final Color highlight;

  const _SummaryStat({
    required this.label,
    required this.value,
    this.highlight = AppColors.warmIvory,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.sans(
            size: 11.5,
            color: alphaColor(AppColors.warmIvory, 0.78),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: AppTheme.serif(
            size: 18,
            color: highlight,
          ),
        ),
      ],
    );
  }
}
