import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../../data/repositories/item_repository.dart';
import '../core/formatters.dart';
import '../core/item_card.dart';
import '../core/item_labels.dart';
import '../core/launchers.dart';
import '../core/load_status.dart';
import '../core/state_views.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import '../rating/rating_section.dart';
import 'contact_bar.dart';
import 'expandable_description.dart';
import 'item_detail_view_model.dart';

String _kategoriLabel(Kategori k) => switch (k) {
      Kategori.wisata => 'Wisata',
      Kategori.penginapan => 'Penginapan',
      Kategori.kuliner => 'Kuliner',
      Kategori.event => 'Event',
    };

IconData _kategoriIcon(Kategori k) => switch (k) {
      Kategori.wisata => Icons.landscape_rounded,
      Kategori.penginapan => Icons.hotel_rounded,
      Kategori.kuliner => Icons.restaurant_rounded,
      Kategori.event => Icons.celebration_rounded,
    };

class ItemDetailPage extends StatelessWidget {
  const ItemDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => ItemDetailViewModel(c.read<ItemRepository>(), id),
      child: const _DetailBody(),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemDetailViewModel>();
    switch (vm.status) {
      case LoadStatus.loading:
        return Scaffold(appBar: AppBar(), body: const LoadingView());
      case LoadStatus.error:
        return Scaffold(
          appBar: AppBar(),
          body: ErrorView(
            message: 'Gagal memuat data. Periksa koneksi lalu coba lagi.',
            onRetry: vm.load,
          ),
        );
      case LoadStatus.empty:
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyView(message: 'Data tidak ditemukan.'),
        );
      case LoadStatus.ready:
        return _DetailContent(item: vm.item!);
    }
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final isEvent = item.kategori == Kategori.event;
    final hasJam = !isEvent && item.jamBuka != null && item.jamTutup != null;
    final tanggal = tanggalLabel(item);
    final harga = hargaLabel(item);

    final footer = <String>[
      if (item.updatedAt != null)
        'Diperbarui ${formatTanggal(item.updatedAt!)}',
      if (item.sumber != null) 'Sumber: ${item.sumber}',
    ].join(' · ');

    final hasInfo = hasJam ||
        tanggal != null ||
        item.alamat != null ||
        item.kontak != null ||
        item.sumber != null;

    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      bottomNavigationBar: ContactBar(item: item),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 290,
            backgroundColor: h.AppColors.darkGreen,
            foregroundColor: h.AppColors.warmIvory,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: h.alphaColor(h.AppColors.deepNight, 0.65),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: h.AppColors.warmIvory,
                    size: 20,
                  ),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ItemPhoto(
                    foto: item.foto,
                    width: double.infinity,
                    height: 290,
                    radius: 0,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          h.alphaColor(h.AppColors.deepNight, 0.25),
                          Colors.transparent,
                          h.alphaColor(h.AppColors.deepNight, 0.65),
                        ],
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: hm.PucukRebungBorder(
                      height: 10,
                      innerColor: h.AppColors.warmIvory,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HeritageCategoryBadge(kategori: item.kategori),
                      if (isEvent) EventBadge(item: item),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.nama,
                    style: h.AppTheme.serif(
                      size: 26,
                      color: h.AppColors.darkGreen,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      RatingChip(item: item),
                      const Spacer(),
                      if (harga != null)
                        Text(
                          harga,
                          style: h.AppTheme.serif(
                            size: 20,
                            color: h.AppColors.emerald,
                          ),
                        ),
                    ],
                  ),
                  const hm.MalayArchDivider(verticalPadding: 14),
                  Text(
                    'Tentang Lokasi',
                    style: h.AppTheme.serif(
                      size: 17.5,
                      color: h.AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (item.deskripsi.isNotEmpty)
                    ExpandableDescription(
                      judul: item.nama,
                      text: item.deskripsi,
                    ),
                  if (hasInfo) ...[
                    const SizedBox(height: 16),
                    hc.HeritageCard(
                      enterIndex: 2,
                      child: Column(
                        children: [
                          if (hasJam) ...[
                            _InfoRowJam(
                              jamBuka: item.jamBuka,
                              jamTutup: item.jamTutup,
                            ),
                            const Divider(
                              height: 18,
                              color: h.AppColors.ivoryBorder,
                            ),
                          ],
                          if (tanggal != null) ...[
                            _InfoRow(
                              icon: Icons.event,
                              label: 'Jadwal Event',
                              value: tanggal,
                            ),
                            const Divider(
                              height: 18,
                              color: h.AppColors.ivoryBorder,
                            ),
                          ],
                          if (item.alamat != null) ...[
                            _InfoRow(
                              icon: Icons.location_on_outlined,
                              label: 'Alamat',
                              value: item.alamat!,
                            ),
                            const Divider(
                              height: 18,
                              color: h.AppColors.ivoryBorder,
                            ),
                          ],
                          if (item.kontak != null) ...[
                            _InfoRow(
                              icon: Icons.call_outlined,
                              label: 'Kontak',
                              value: item.kontak!,
                            ),
                            const Divider(
                              height: 18,
                              color: h.AppColors.ivoryBorder,
                            ),
                          ],
                          if (item.sumber != null)
                            _InfoRow(
                              icon: Icons.verified_outlined,
                              label: 'Sumber Data',
                              value: item.sumber!,
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => bukaGoogleMaps(context, item),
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
                        textStyle: h.AppTheme.sans(
                          size: 14,
                          weight: FontWeight.w600,
                          color: h.AppColors.emerald,
                        ),
                      ),
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Google Maps'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  RatingSection(item: item),
                  if (footer.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      footer,
                      style: h.AppTheme.sans(
                        size: 11.5,
                        color: h.AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeritageCategoryBadge extends StatelessWidget {
  const _HeritageCategoryBadge({required this.kategori});

  final Kategori kategori;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: h.AppColors.softEmerald,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: h.alphaColor(h.AppColors.emerald, 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _kategoriIcon(kategori),
            size: 13,
            color: h.AppColors.emerald,
          ),
          const SizedBox(width: 4),
          Text(
            _kategoriLabel(kategori),
            style: h.AppTheme.sans(
              size: 11,
              weight: FontWeight.w700,
              color: h.AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: h.AppColors.emerald),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: h.AppTheme.sans(
                  size: 11.5,
                  color: h.AppColors.muted,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: h.AppTheme.sans(
                  size: 13,
                  color: h.AppColors.ink,
                  weight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRowJam extends StatelessWidget {
  const _InfoRowJam({required this.jamBuka, required this.jamTutup});

  final String? jamBuka;
  final String? jamTutup;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.schedule_rounded,
          size: 19,
          color: h.AppColors.emerald,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jam Operasional',
                style: h.AppTheme.sans(
                  size: 11.5,
                  color: h.AppColors.muted,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  OpenBadge(jamBuka: jamBuka, jamTutup: jamTutup),
                  const SizedBox(width: 6),
                  Text(
                    '$jamBuka–$jamTutup',
                    style: h.AppTheme.sans(
                      size: 13,
                      color: h.AppColors.ink,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}