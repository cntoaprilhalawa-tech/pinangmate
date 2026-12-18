import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../../data/models/plan.dart';
import '../auth/auth_view_model.dart';
import '../core/formatters.dart';

import '../heritage/core/theme.dart' as h;
import '../heritage/shared/common.dart' as hc;

import 'plan_format.dart';
import 'plan_view_model.dart';

class PlanResultPage extends StatelessWidget {
  const PlanResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlanViewModel>();
    final plan = vm.plan;
    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: h.AppColors.warmIvory,
        foregroundColor: h.AppColors.darkGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Rencanamu',
          style: h.AppTheme.serif(
            size: 20,
            color: h.AppColors.darkGreen,
          ),
        ),
      ),
      body: plan == null
          ? hc.EmptyStateView(
              icon: Icons.luggage_outlined,
              title: 'Belum ada rencana',
              subtitle: 'Susun dulu lewat form.',
              actionLabel: 'Susun Rencana',
              onAction: () => context.go('/rencana'),
            )
          : PlanBody(plan: plan),
      bottomNavigationBar: plan == null ? null : _SaveBar(vm: vm),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.vm});

  final PlanViewModel vm;

  Future<void> _simpan(BuildContext context) async {
    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await vm.simpan(uid);
    if (ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(vm.pesanSimpan ?? 'Rencana tersimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      color: h.AppColors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (vm.errorSimpan != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    vm.errorSimpan!,
                    style: h.AppTheme.sans(
                      size: 12,
                      color: h.AppColors.danger,
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: hc.GoldButton(
                      label: vm.menyimpan
                          ? 'Menyimpan…'
                          : (vm.tersimpan
                              ? 'Tersimpan'
                              : 'Simpan Rencana'),
                      icon: Icons.bookmark_add_outlined,
                      onPressed: (vm.tersimpan || vm.menyimpan)
                          ? null
                          : () => _simpan(context),
                    ),
                  ),
                  if (vm.tersimpan) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () =>
                          context.push('/rencana/tersimpan'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: h.AppColors.emerald,
                        side: const BorderSide(
                          color: h.AppColors.antiqueGold,
                          width: 1.4,
                        ),
                        minimumSize: const Size(64, 48),
                      ),
                      child: const Text('Lihat'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _ikon(Kategori k) {
  switch (k) {
    case Kategori.wisata:
      return Icons.landscape_outlined;
    case Kategori.kuliner:
      return Icons.ramen_dining_outlined;
    case Kategori.event:
      return Icons.celebration_outlined;
    case Kategori.penginapan:
      return Icons.hotel_outlined;
  }
}

String _biayaLabel(PlanEntry e) {
  switch (e.kategori) {
    case Kategori.kuliner:
      return e.biaya > 0 ? 'mulai ${formatRupiah(e.biaya)}' : '-';
    case Kategori.penginapan:
      return '${formatRupiah(e.biaya)} / malam';
    case Kategori.wisata:
    case Kategori.event:
      return formatRupiah(e.biaya);
  }
}

class PlanBody extends StatelessWidget {
  const PlanBody({super.key, required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final awal = plan.hari.first.tanggal;
    final akhir = plan.hari.last.tanggal;
    final anggaran = plan.input.anggaran;
    final sisa = anggaran - plan.total;
    final lebih = sisa < 0 && anggaran > 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        hc.HeritageCard(
          enterIndex: 0,
          color: h.AppColors.darkGreen,
          borderColor: h.AppColors.antiqueGold,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${rentangTanggal(awal, akhir)} · ${plan.hari.length} hari',
                style: h.AppTheme.sans(
                  size: 12,
                  color: h.AppColors.paleGold,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                rupiah(plan.total),
                style: h.AppTheme.serif(
                  size: 26,
                  color: h.AppColors.warmIvory,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                anggaran > 0
                    ? (sisa >= 0
                        ? 'dari anggaran ${rupiah(anggaran)} (sisa ${rupiah(sisa)})'
                        : 'melebihi anggaran ${rupiah(anggaran)} sebesar ${rupiah(-sisa)}')
                    : 'tanpa batas anggaran',
                style: h.AppTheme.sans(
                  size: 12,
                  color: lebih
                      ? const Color(0xFFFFB4A9)
                      : h.alphaColor(h.AppColors.warmIvory, 0.85),
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Estimasi untuk 1 orang. Harga kuliner dan penginapan adalah harga mulai dari dan bisa berubah.',
                style: h.AppTheme.sans(
                  size: 11.5,
                  color: h.alphaColor(h.AppColors.warmIvory, 0.75),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        if (plan.catatan.isNotEmpty) ...[
          const SizedBox(height: 12),
          hc.HeritageCard(
            enterIndex: 1,
            color: h.AppColors.paleGold,
            borderColor: h.AppColors.antiqueGold,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in plan.catatan)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 17,
                          color: h.AppColors.emerald,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            c,
                            style: h.AppTheme.sans(
                              size: 12.5,
                              color: h.AppColors.ink,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (plan.penginapan != null) ...[
          const SizedBox(height: 12),
          hc.HeritageCard(
            enterIndex: 2,
            padding: const EdgeInsets.all(12),
            onTap: () =>
                context.push('/item/${plan.penginapan!.itemId}'),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: h.AppColors.softEmerald,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _ikon(Kategori.penginapan),
                    color: h.AppColors.emerald,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PENGINAPAN (${plan.malam} MALAM)',
                        style: h.AppTheme.sans(
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: h.AppColors.antiqueGold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        plan.penginapan!.nama,
                        style: h.AppTheme.sans(
                          size: 14,
                          weight: FontWeight.w700,
                          color: h.AppColors.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Menginap ${plan.malam} malam · ${_biayaLabel(plan.penginapan!)}',
                        style: h.AppTheme.sans(
                          size: 11.5,
                          color: h.AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: h.AppColors.antiqueGold,
                ),
              ],
            ),
          ),
        ],
        for (var i = 0; i < plan.hari.length; i++) ...[
          Padding(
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
                      colors: [
                        h.AppColors.lightGold,
                        h.AppColors.antiqueGold,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Hari ${i + 1} · ${tanggalLengkap(plan.hari[i].tanggal)}',
                    style: h.AppTheme.serif(
                      size: 16,
                      color: h.AppColors.darkGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (plan.hari[i].entries.isEmpty)
            Text(
              'Belum ada jadwal di hari ini.',
              style: h.AppTheme.sans(
                size: 12.5,
                color: h.AppColors.muted,
              ),
            )
          else
            for (var j = 0; j < plan.hari[i].entries.length; j++)
              _TimelineTile(
                entry: plan.hari[i].entries[j],
                last: j == plan.hari[i].entries.length - 1,
                onTap: () => context
                    .push('/item/${plan.hari[i].entries[j].itemId}'),
              ),
        ],
        const SizedBox(height: 22),
        OutlinedButton.icon(
          onPressed: () => context.pop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: h.AppColors.emerald,
            side: const BorderSide(
              color: h.AppColors.antiqueGold,
              width: 1.4,
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.tune),
          label: const Text('Ubah pengaturan'),
        ),
      ],
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.entry,
    required this.last,
    required this.onTap,
  });

  final PlanEntry entry;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 48,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                entry.jam,
                style: h.AppTheme.sans(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: h.AppColors.darkGreen,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 22,
            child: Column(
              children: [
                const SizedBox(height: 18),
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: h.AppColors.emerald,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: last
                        ? Colors.transparent
                        : h.AppColors.ivoryBorder,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: hc.HeritageCard(
                padding: const EdgeInsets.all(12),
                onTap: onTap,
                child: Row(
                  children: [
                    Icon(
                      _ikon(entry.kategori),
                      color: h.AppColors.emerald,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: h.AppTheme.sans(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: h.AppColors.darkGreen,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _biayaLabel(entry),
                      style: h.AppTheme.sans(
                        size: 11.5,
                        color: h.AppColors.muted,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}