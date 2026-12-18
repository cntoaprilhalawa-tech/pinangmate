import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/services/connectivity_service.dart';
import '../../data/services/location_service.dart';
import '../core/formatters.dart';
import '../core/item_card.dart';
import '../core/item_labels.dart';
import '../core/load_status.dart';
import '../core/state_views.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/animations.dart' as ha;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import '../wishlist/favorite_button.dart';
import 'category_list_view_model.dart';

Kategori kategoriFromRoute(String? name) => Kategori.values.firstWhere(
      (k) => k.name == name,
      orElse: () => Kategori.wisata,
    );

String judulKategori(Kategori k) {
  switch (k) {
    case Kategori.wisata:
      return 'Wisata';
    case Kategori.penginapan:
      return 'Penginapan';
    case Kategori.kuliner:
      return 'Kuliner';
    case Kategori.event:
      return 'Event';
  }
}

String _cap(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key, required this.kategori});

  final Kategori kategori;

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  final _search = TextEditingController();
  final _conn = ConnectivityService();

  @override
  void dispose() {
    _search.dispose();
    _conn.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh(CategoryListViewModel vm) async {
    final offline = await _conn.check();
    if (!mounted) return;

    if (offline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text('Sedang offline. Periksa koneksi internet.'),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    vm.retry();
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    final kategori = widget.kategori;
    return ChangeNotifierProvider(
      create: (c) => CategoryListViewModel(
        c.read<ItemRepository>(),
        kategori,
        c.read<LocationService>(),
      ),
      child: _CategoryListScaffold(
        kategori: kategori,
        search: _search,
        onRefresh: _handleRefresh,
      ),
    );
  }
}

class _CategoryListScaffold extends StatelessWidget {
  const _CategoryListScaffold({
    required this.kategori,
    required this.search,
    required this.onRefresh,
  });

  final Kategori kategori;
  final TextEditingController search;
  final Future<void> Function(CategoryListViewModel vm) onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      appBar: AppBar(
        toolbarHeight: 68,
        backgroundColor: h.AppColors.warmIvory,
        foregroundColor: h.AppColors.darkGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judulKategori(kategori),
              style: h.AppTheme.serif(
                size: 20,
                color: h.AppColors.darkGreen,
              ),
            ),
            Text(
              'Jelajah Kepulauan Riau',
              style: h.AppTheme.sans(
                size: 11.5,
                color: h.AppColors.muted,
              ),
            ),
          ],
        ),
        actions: [
          Consumer<CategoryListViewModel>(
            builder: (context, vm, child) => IconButton(
              icon: const Icon(Icons.refresh_rounded),
              color: h.AppColors.darkGreen,
              tooltip: 'Muat ulang',
              onPressed: () => onRefresh(vm),
            ),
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
          _StickyFilter(kategori: kategori, search: search),
          const _OfflineBanner(),
          Expanded(
            child: _Body(
              kategori: kategori,
              search: search,
              onRefresh: onRefresh,
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyFilter extends StatelessWidget {
  const _StickyFilter({required this.kategori, required this.search});

  final Kategori kategori;
  final TextEditingController search;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoryListViewModel>();
    final tags = vm.tags;
    return Container(
      color: h.AppColors.warmIvory,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: search,
                  onChanged: vm.setQuery,
                  textInputAction: TextInputAction.search,
                  style: h.AppTheme.sans(
                    size: 13.5,
                    color: h.AppColors.ink,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'Temukan ${judulKategori(kategori).toLowerCase()}…',
                    hintStyle: h.AppTheme.sans(
                      size: 13,
                      color: h.AppColors.muted,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: h.AppColors.emerald,
                    ),
                    suffixIcon: vm.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                            ),
                            onPressed: () {
                              search.clear();
                              vm.setQuery('');
                            },
                          ),
                    filled: true,
                    fillColor: h.AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(
                        color: h.AppColors.ivoryBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(
                        color: h.AppColors.ivoryBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(
                        color: h.AppColors.emerald,
                        width: 1.6,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _HeritageChip(
                          label: 'Semua',
                          selected: vm.tag == null,
                          onTap: () => vm.setTag(null),
                        ),
                        for (final t in tags) ...[
                          const SizedBox(width: 8),
                          _HeritageChip(
                            label: _cap(t),
                            selected: vm.tag == t,
                            onTap: () => vm.setTag(t),
                          ),
                        ],
                        const SizedBox(width: 8),
                        _HeritageChip(
                          label: vm.harga == HargaFilter.semua
                              ? 'Harga'
                              : vm.harga.label,
                          selected: vm.harga != HargaFilter.semua,
                          avatar: const Icon(
                            Icons.sell_outlined,
                            size: 14,
                            color: h.AppColors.emerald,
                          ),
                          onTap: () => _pilihHarga(context, vm),
                        ),
                        const SizedBox(width: 8),
                        _HeritageChip(
                          label: 'Terdekat',
                          selected: vm.terdekat,
                          avatar: vm.lokasiLoading
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.near_me_outlined,
                                  size: 14,
                                  color: h.AppColors.emerald,
                                ),
                          onTap: vm.lokasiLoading
                              ? null
                              : () => _terdekat(context, vm),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(
            height: 1,
            color: h.AppColors.ivoryBorder,
          ),
        ],
      ),
    );
  }

  void _pilihHarga(BuildContext context, CategoryListViewModel vm) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: h.AppColors.warmIvory,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final hFilter in HargaFilter.values)
              ListTile(
                title: Text(
                  hFilter.label,
                  style: h.AppTheme.sans(
                    size: 13.5,
                    weight: FontWeight.w600,
                    color: h.AppColors.darkGreen,
                  ),
                ),
                trailing: vm.harga == hFilter
                    ? const Icon(
                        Icons.check_rounded,
                        color: h.AppColors.emerald,
                      )
                    : null,
                onTap: () {
                  vm.setHarga(hFilter);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _terdekat(
    BuildContext context,
    CategoryListViewModel vm,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final pesan = await vm.toggleTerdekat();
    if (pesan == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(pesan),
        action: vm.lokasiDitolakPermanen
            ? SnackBarAction(
                label: 'Pengaturan',
                onPressed: vm.bukaPengaturan,
              )
            : null,
      ),
    );
  }
}

class _HeritageChip extends StatelessWidget {
  const _HeritageChip({
    required this.label,
    required this.selected,
    this.onTap,
    this.avatar,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? avatar;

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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (avatar != null) ...[
              avatar!,
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: h.AppTheme.sans(
                size: 12,
                weight: FontWeight.w600,
                color: selected
                    ? h.AppColors.warmIvory
                    : h.AppColors.darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.kategori,
    required this.search,
    required this.onRefresh,
  });

  final Kategori kategori;
  final TextEditingController search;
  final Future<void> Function(CategoryListViewModel vm) onRefresh;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoryListViewModel>();
    return switch (vm.status) {
      LoadStatus.loading => const LoadingView(),
      LoadStatus.error => ErrorView(
          message: 'Gagal memuat data. Periksa koneksi lalu coba lagi.',
          onRetry: vm.retry,
        ),
      LoadStatus.empty => hc.EmptyStateView(
          icon: Icons.inbox_outlined,
          title: 'Belum ada data',
          subtitle:
              'Data ${judulKategori(kategori).toLowerCase()} belum tersedia.',
        ),
      LoadStatus.ready => _Hasil(
          vm: vm,
          search: search,
          onRefresh: onRefresh,
        ),
    };
  }
}

class _Hasil extends StatelessWidget {
  const _Hasil({
    required this.vm,
    required this.search,
    required this.onRefresh,
  });

  final CategoryListViewModel vm;
  final TextEditingController search;
  final Future<void> Function(CategoryListViewModel vm) onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = vm.filtered;
    if (list.isEmpty) {
      return hc.EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'Belum ada yang cocok',
        subtitle: 'Coba ubah kata kunci pencarian atau reset filter.',
        actionLabel: vm.filterAktif ? 'Reset filter' : null,
        onAction: vm.filterAktif
            ? () {
                search.clear();
                vm.reset();
              }
            : null,
      );
    }
    return RefreshIndicator(
      color: h.AppColors.emerald,
      backgroundColor: h.AppColors.white,
      onRefresh: () => onRefresh(vm),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 80),
        itemCount: list.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = list[index];
          return ha.FadeSlideIn(
            delay: ha.staggerDelay(index, stepMs: 60, maxSteps: 7),
            child: _HeritageItemCard(
              item: item,
              jarak: vm.jarakLabel(item),
              onTap: () => context.push('/item/${item.id}'),
            ),
          );
        },
      ),
    );
  }
}

class _HeritageItemCard extends StatelessWidget {
  const _HeritageItemCard({
    required this.item,
    required this.onTap,
    this.jarak,
  });

  final Item item;
  final VoidCallback onTap;
  final String? jarak;

  @override
  Widget build(BuildContext context) {
    final harga = hargaLabel(item);
    final isEvent = item.kategori == Kategori.event;

    return hc.HeritageCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ItemPhoto(
            foto: item.foto,
            width: 108,
            height: 122,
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
                    size: 14.5,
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
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (harga != null)
                      Expanded(
                        child: Text(
                          harga,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: h.AppTheme.sans(
                            size: 12.5,
                            weight: FontWeight.w800,
                            color: h.AppColors.emerald,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    if (jarak != null) ...[
                      const Icon(
                        Icons.near_me_outlined,
                        size: 13,
                        color: h.AppColors.muted,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        jarak!,
                        style: h.AppTheme.sans(
                          size: 11,
                          color: h.AppColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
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

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoryListViewModel>();
    if (!vm.offline) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      color: h.AppColors.amber,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 16,
            color: h.AppColors.deepNight,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Mode offline: menampilkan data tersimpan.',
              style: h.AppTheme.sans(
                size: 12,
                weight: FontWeight.w600,
                color: h.AppColors.deepNight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}