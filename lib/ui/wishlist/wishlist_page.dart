import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../category/category_list_page.dart' show judulKategori;
import '../core/formatters.dart';
import '../core/item_card.dart';
import '../core/item_labels.dart';
import '../core/load_status.dart';
import '../core/state_views.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/animations.dart' as ha;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import '../plan/plan_view_model.dart';
import 'favorite_button.dart';
import 'wishlist_view_model.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WishlistViewModel>();
    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: h.AppColors.warmIvory,
        foregroundColor: h.AppColors.darkGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Wishlist',
          style: h.AppTheme.serif(
            size: 20,
            color: h.AppColors.darkGreen,
          ),
        ),
      ),
      body: Column(
        children: [
          const hm.PucukRebungBorder(
            height: 5,
            flip: true,
            innerColor: h.AppColors.warmIvory,
          ),
          Expanded(
            child: switch (vm.status) {
              LoadStatus.loading => const LoadingView(),
              LoadStatus.error => ErrorView(
                  message:
                      'Gagal memuat wishlist. Periksa koneksi lalu coba lagi.',
                  onRetry: vm.retry,
                ),
              LoadStatus.empty => hc.EmptyStateView(
                  icon: Icons.favorite_border_rounded,
                  title: 'Belum ada favorit',
                  subtitle:
                      'Tekan ikon hati pada tempat yang kamu suka untuk menyimpannya di sini.',
                  actionLabel: 'Jelajahi wisata',
                  onAction: () => context.go('/kategori/wisata'),
                ),
              LoadStatus.ready => _Ready(vm: vm),
            },
          ),
        ],
      ),
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({required this.vm});

  final WishlistViewModel vm;

  void _tambahKeRencana(BuildContext context, List<Item> tampil) {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final baru = context.read<PlanViewModel>().tambahBanyak(tampil);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          baru > 0
              ? '$baru tempat ditambahkan ke rencana.'
              : 'Semua favorit ini sudah ada di rencana.',
        ),
        action: SnackBarAction(
          label: 'Lihat',
          onPressed: () => router.go('/rencana'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tampil = vm.tampil;
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Row(
            children: [
              _HeritageChip(
                label: 'Semua (${vm.items.length})',
                selected: vm.kategoriFilter == null,
                onTap: () => vm.setFilter(null),
              ),
              for (final k in Kategori.values)
                if (vm.jumlah(k) > 0) ...[
                  const SizedBox(width: 8),
                  _HeritageChip(
                    label: '${judulKategori(k)} (${vm.jumlah(k)})',
                    selected: vm.kategoriFilter == k,
                    onTap: () => vm.setFilter(k),
                  ),
                ],
            ],
          ),
        ),
        const Divider(
          height: 1,
          color: h.AppColors.ivoryBorder,
        ),
        Expanded(
          child: tampil.isEmpty
              ? hc.EmptyStateView(
                  icon: Icons.favorite_border_rounded,
                  title: 'Tidak ada favorit',
                  subtitle: 'Tidak ada favorit untuk jenis ini.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                  itemCount: tampil.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final item = tampil[i];
                    return ha.FadeSlideIn(
                      delay: ha.staggerDelay(i, stepMs: 60, maxSteps: 7),
                      child: _WishlistCard(
                        item: item,
                        onTap: () => context.push('/item/${item.id}'),
                      ),
                    );
                  },
                ),
        ),
        Material(
          elevation: 3,
          color: h.AppColors.white,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: hc.GoldButton(
                  label:
                      'Tambahkan ${tampil.length} favorit ke rencana',
                  icon: Icons.luggage_outlined,
                  onPressed: tampil.isEmpty
                      ? null
                      : () => _tambahKeRencana(context, tampil),
                ),
              ),
            ),
          ),
        ),
      ],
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
  final VoidCallback? onTap;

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

class _WishlistCard extends StatelessWidget {
  const _WishlistCard({
    required this.item,
    required this.onTap,
  });

  final Item item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isEvent = item.kategori == Kategori.event;
    final harga = hargaLabel(item);
    return hc.HeritageCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ItemPhoto(
            foto: item.foto,
            width: 96,
            height: 108,
            radius: 14,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: h.AppTheme.sans(
                    size: 14,
                    weight: FontWeight.w700,
                    color: h.AppColors.darkGreen,
                    height: 1.25,
                  ),
                ),
                if (item.alamat != null && item.alamat!.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: h.AppColors.muted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.alamat!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: h.AppTheme.sans(
                            size: 11,
                            color: h.AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (item.ratingCount > 0) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: h.AppColors.antiqueGold,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        formatRating(item.ratingAvg, item.ratingCount),
                        style: h.AppTheme.sans(
                          size: 11,
                          weight: FontWeight.w700,
                          color: h.AppColors.darkGreen,
                        ),
                      ),
                    ] else
                      Text(
                        'Belum ada nilai',
                        style: h.AppTheme.sans(
                          size: 11,
                          color: h.AppColors.muted,
                        ),
                      ),
                    const SizedBox(width: 8),
                    if (isEvent)
                      EventBadge(item: item)
                    else
                      OpenBadge(
                        jamBuka: item.jamBuka,
                        jamTutup: item.jamTutup,
                      ),
                  ],
                ),
                if (harga != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    harga,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: h.AppTheme.sans(
                      size: 12.5,
                      weight: FontWeight.w800,
                      color: h.AppColors.emerald,
                    ),
                  ),
                ],
              ],
            ),
          ),
          FavoriteButton(
            itemId: item.id,
            ukuran: const Size(40, 40),
          ),
        ],
      ),
    );
  }
}