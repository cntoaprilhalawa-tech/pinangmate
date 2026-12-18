import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../../data/repositories/plan_repository.dart';
import '../category/category_list_page.dart' show judulKategori;
import '../core/formatters.dart';
import '../core/item_card.dart' show ItemPhoto, OpenBadge, EventBadge;
import '../core/item_labels.dart';
import '../core/load_status.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/animations.dart' as ha;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import 'search_view_model.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => SearchViewModel(c.read<PlanRepository>()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();
    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: h.AppColors.warmIvory,
        foregroundColor: h.AppColors.darkGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: vm.setQuery,
          style: h.AppTheme.sans(size: 14, color: h.AppColors.ink),
          decoration: InputDecoration(
            hintText: 'Temukan destinasi…',
            hintStyle: h.AppTheme.sans(size: 14, color: h.AppColors.muted),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: h.AppColors.emerald,
            ),
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (vm.query.isNotEmpty)
            IconButton(
              tooltip: 'Hapus pencarian',
              icon: const Icon(Icons.close_rounded),
              color: h.AppColors.darkGreen,
              onPressed: () {
                _controller.clear();
                vm.setQuery('');
              },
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                _HeritageChip(
                  label: 'Semua',
                  selected: vm.kategori == null,
                  onTap: () => vm.setKategori(null),
                ),
                for (final k in Kategori.values) ...[
                  const SizedBox(width: 8),
                  _HeritageChip(
                    label: judulKategori(k),
                    selected: vm.kategori == k,
                    onTap: () => vm.setKategori(k),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: h.AppColors.ivoryBorder),
          const Expanded(child: _Hasil()),
        ],
      ),
    );
  }
}

class _Hasil extends StatelessWidget {
  const _Hasil();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();

    switch (vm.status) {
      case LoadStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: h.AppColors.emerald),
        );
      case LoadStatus.error:
        return hc.EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: 'Gagal memuat data',
          subtitle: 'Periksa koneksi lalu coba lagi.',
          actionLabel: 'Coba lagi',
          onAction: vm.muat,
        );
      case LoadStatus.empty:
        return const hc.EmptyStateView(
          icon: Icons.inbox_outlined,
          title: 'Belum ada data',
          subtitle: 'Belum ada data untuk dicari.',
        );
      case LoadStatus.ready:
        break;
    }

    if (!vm.adaQuery) {
      return const hc.EmptyStateView(
        icon: Icons.search_rounded,
        title: 'Cari destinasi',
        subtitle:
            'Ketik nama tempat, alamat, atau minat, misalnya "sejarah".',
      );
    }

    final hasil = vm.hasil;
    if (hasil.isEmpty) {
      return hc.EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'Tidak ada hasil',
        subtitle: 'Tidak ada hasil untuk "${vm.query.trim()}".',
      );
    }

    final grup = <Kategori, List<Item>>{};
    for (final i in hasil) {
      grup.putIfAbsent(i.kategori, () => []).add(i);
    }

    final anak = <Widget>[];
    for (final k in Kategori.values) {
      final list = grup[k];
      if (list == null) continue;
      anak.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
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
              Text(
                '${judulKategori(k)} (${list.length})',
                style: h.AppTheme.serif(
                  size: 16,
                  color: h.AppColors.darkGreen,
                ),
              ),
            ],
          ),
        ),
      );
      for (final item in list) {
        anak.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            child: ha.FadeSlideIn(
              child: _SearchCard(
                item: item,
                onTap: () => context.push('/item/${item.id}'),
              ),
            ),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      children: anak,
    );
  }
}

class _SearchCard extends StatelessWidget {
  const _SearchCard({required this.item, required this.onTap});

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
            width: 84,
            height: 96,
            radius: 12,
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
                  const SizedBox(height: 4),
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