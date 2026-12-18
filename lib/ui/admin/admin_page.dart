import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../../data/repositories/item_repository.dart';
import '../category/category_list_page.dart' show judulKategori;
import '../core/item_card.dart' show ItemPhoto;
import '../core/load_status.dart';
import '../core/state_views.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/animations.dart' as ha;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import 'admin_list_view_model.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: Kategori.values.length,
      child: Scaffold(
        backgroundColor: h.AppColors.warmIvory,
        appBar: AppBar(
          backgroundColor: h.AppColors.warmIvory,
          foregroundColor: h.AppColors.darkGreen,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Panel Admin',
            style: h.AppTheme.serif(
              size: 20,
              color: h.AppColors.darkGreen,
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            labelColor: h.AppColors.darkGreen,
            unselectedLabelColor: h.AppColors.muted,
            indicatorColor: h.AppColors.antiqueGold,
            labelStyle: h.AppTheme.sans(
              size: 13,
              weight: FontWeight.w700,
            ),
            unselectedLabelStyle: h.AppTheme.sans(
              size: 13,
              weight: FontWeight.w500,
            ),
            tabs: [
              for (final k in Kategori.values) Tab(text: judulKategori(k)),
            ],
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
              child: TabBarView(
                children: [
                  for (final k in Kategori.values) _AdminList(kategori: k),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminList extends StatelessWidget {
  const _AdminList({required this.kategori});

  final Kategori kategori;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) =>
          AdminListViewModel(c.read<ItemRepository>(), kategori),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: h.AppColors.antiqueGold,
          foregroundColor: h.AppColors.deepNight,
          onPressed: () =>
              context.push('/admin/form?kategori=${kategori.name}'),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah'),
        ),
        body: _Body(kategori: kategori),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.kategori});

  final Kategori kategori;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminListViewModel>();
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
      LoadStatus.ready => ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
          itemCount: vm.items.length,
          separatorBuilder: (context, i) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final item = vm.items[i];
            return ha.FadeSlideIn(
              delay: ha.staggerDelay(i, stepMs: 50, maxSteps: 6),
              child: _AdminTile(item: item),
            );
          },
        ),
    };
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final alamat = item.alamat ?? '—';
    return hc.HeritageCard(
      padding: const EdgeInsets.all(10),
      onTap: () => context.push('/admin/form?id=${item.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ItemPhoto(
            foto: item.foto,
            width: 72,
            height: 72,
            radius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: h.AppTheme.sans(
                    size: 14,
                    weight: FontWeight.w700,
                    color: h.AppColors.darkGreen,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.aktif ? alamat : 'Nonaktif · $alamat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: h.AppTheme.sans(
                    size: 11.5,
                    color: item.aktif
                        ? h.AppColors.muted
                        : h.AppColors.danger,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: item.aktif
                        ? h.alphaColor(h.AppColors.success, 0.12)
                        : h.alphaColor(h.AppColors.danger, 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.aktif
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 12,
                        color: item.aktif
                            ? h.AppColors.success
                            : h.AppColors.danger,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.aktif ? 'Aktif' : 'Nonaktif',
                        style: h.AppTheme.sans(
                          size: 10,
                          weight: FontWeight.w700,
                          color: item.aktif
                              ? h.AppColors.success
                              : h.AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'ubah') context.push('/admin/form?id=${item.id}');
              if (v == 'hapus') _hapus(context, item);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'ubah', child: Text('Ubah')),
              PopupMenuItem(value: 'hapus', child: Text('Hapus')),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> _hapus(BuildContext context, Item item) async {
  final repo = context.read<ItemRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus data?'),
      content: Text('"${item.nama}" akan dihapus permanen.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  try {
    await repo.delete(item.id);
    messenger.showSnackBar(
      SnackBar(content: Text('${item.nama} dihapus.')),
    );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Gagal menghapus. Cek izin admin.')),
    );
  }
}