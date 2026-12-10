import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../data/services/connectivity_service.dart';
import '../../data/services/location_service.dart';
import '../../data/models/item.dart';
import '../../data/repositories/item_repository.dart';
import '../core/item_card.dart';
import '../core/load_status.dart';
import '../core/state_views.dart';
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

    // Online → reload data
    vm.retry();
    // Beri waktu supaya RefreshIndicator sempat berputar & stream emit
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
      appBar: AppBar(
        title: Text(judulKategori(kategori)),
        actions: [
          Consumer<CategoryListViewModel>(
            builder: (_, vm, _) => IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Muat ulang',
              onPressed: () => onRefresh(vm),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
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
    final cs = Theme.of(context).colorScheme;
    final tags = vm.tags;
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: search,
                  onChanged: vm.setQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText:
                        'Temukan ${judulKategori(kategori).toLowerCase()}…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: vm.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              search.clear();
                              vm.setQuery('');
                            },
                          ),
                    filled: true,
                    fillColor: cs.surfaceContainerHighest,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Semua'),
                          selected: vm.tag == null,
                          onSelected: (_) => vm.setTag(null),
                        ),
                        for (final t in tags) ...[
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(_cap(t)),
                            selected: vm.tag == t,
                            onSelected: (_) => vm.setTag(t),
                          ),
                        ],
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(
                            vm.harga == HargaFilter.semua
                                ? 'Harga ▾'
                                : '${vm.harga.label} ▾',
                          ),
                          selected: vm.harga != HargaFilter.semua,
                          onSelected: (_) => _pilihHarga(context, vm),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          avatar: vm.lokasiLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.near_me_outlined, size: 18),
                          label: const Text('Terdekat'),
                          selected: vm.terdekat,
                          onSelected: vm.lokasiLoading
                              ? null
                              : (_) => _terdekat(context, vm),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  void _pilihHarga(BuildContext context, CategoryListViewModel vm) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final h in HargaFilter.values)
              ListTile(
                title: Text(h.label),
                trailing: vm.harga == h ? const Icon(Icons.check) : null,
                onTap: () {
                  vm.setHarga(h);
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
            ? SnackBarAction(label: 'Pengaturan', onPressed: vm.bukaPengaturan)
            : null,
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
      LoadStatus.empty => EmptyView(
          message: 'Belum ada data ${judulKategori(kategori).toLowerCase()}.',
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
      return EmptyView(
        icon: Icons.search_off,
        message: 'Tidak ada hasil yang cocok.',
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
      onRefresh: () => onRefresh(vm),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 80),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final item = list[i];
          return ItemCard(
            item: item,
            onTap: () => context.push('/item/${item.id}'),
            jarak: vm.jarakLabel(item),
          );
        },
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
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: cs.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Icon(Icons.cloud_off, size: 16, color: cs.onSecondaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Mode offline: menampilkan data tersimpan.',
              style: TextStyle(fontSize: 12, color: cs.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}