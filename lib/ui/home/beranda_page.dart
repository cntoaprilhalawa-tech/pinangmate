import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../../data/models/popular.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/services/connectivity_service.dart';
import '../../data/services/location_service.dart';
import '../auth/auth_view_model.dart';
import '../category/category_list_view_model.dart';
import '../core/item_card.dart';
import '../core/load_status.dart';
import '../core/state_views.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/animations.dart' as ha;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import 'home_sections.dart';

String _kategoriLabel(Kategori k) => switch (k) {
      Kategori.wisata => 'Wisata',
      Kategori.penginapan => 'Inap',
      Kategori.kuliner => 'Kuliner',
      Kategori.event => 'Event',
    };

IconData _kategoriIcon(Kategori k) => switch (k) {
      Kategori.wisata => Icons.landscape_outlined,
      Kategori.penginapan => Icons.hotel_outlined,
      Kategori.kuliner => Icons.ramen_dining_outlined,
      Kategori.event => Icons.celebration_outlined,
    };

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => CategoryListViewModel(
        c.read<ItemRepository>(),
        Kategori.wisata,
        c.read<LocationService>(),
      ),
      child: const _BerandaView(),
    );
  }
}

class _BerandaView extends StatefulWidget {
  const _BerandaView();

  @override
  State<_BerandaView> createState() => _BerandaViewState();
}

class _BerandaViewState extends State<_BerandaView> {
  final _conn = ConnectivityService();
  bool _sudahCekAwal = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahCekAwal) return;
    _sudahCekAwal = true;
    _inisialisasiKoneksi();
  }

  Future<void> _inisialisasiKoneksi() async {
    final offline = await _conn.check();
    if (offline && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _tampilkanOffline('Sedang offline. Data dari cache lokal.');
      });
    }
    _conn.listen((offline) {
      if (!mounted) return;
      if (offline) {
        _tampilkanOffline('Koneksi terputus. Data dari cache lokal.');
      } else {
        _tampilkanOnline();
      }
    });
  }

  void _tampilkanOffline(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.wifi_off, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(pesan)),
          ],
        ),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _tampilkanOnline() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kembali online.'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _conn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nama = context.watch<AuthViewModel>().user?.displayName?.trim();
    final depan = (nama == null || nama.isEmpty) ? null : nama.split(' ').first;
    final sapaan = depan == null ? 'Halo' : 'Halo, $depan';

    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 320,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        h.AppColors.deepNight,
                        h.AppColors.darkGreen,
                        h.AppColors.emerald,
                      ],
                      stops: [0, 0.6, 1],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: hm.SongketPatternPainter(
                        color: h.alphaColor(h.AppColors.lightGold, 0.10),
                        step: 44,
                      ),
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
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ha.FadeSlideIn(
                          offset: const Offset(0, -14),
                          child: Row(
                            children: [
                              const hm.PinangMateCrest(size: 36, animated: true),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$sapaan 👋',
                                      style: h.AppTheme.sans(
                                        size: 12,
                                        weight: FontWeight.w600,
                                        color: h.AppColors.paleGold,
                                      ),
                                    ),
                                    Text(
                                      'PINANGMATE',
                                      style: h.AppTheme.sans(
                                        size: 15,
                                        weight: FontWeight.w800,
                                        color: h.AppColors.warmIvory,
                                        letterSpacing: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        ha.FadeSlideIn(
                          delay: const Duration(milliseconds: 150),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: h.alphaColor(h.AppColors.antiqueGold, 0.18),
                              border: Border.all(
                                color: h.alphaColor(h.AppColors.lightGold, 0.65),
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              'JELAJAHI KEPULAUAN RIAU',
                              style: h.AppTheme.sans(
                                size: 9.5,
                                weight: FontWeight.w800,
                                color: h.AppColors.paleGold,
                                letterSpacing: 1.25,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ha.FadeSlideIn(
                          delay: const Duration(milliseconds: 260),
                          child: Text(
                            'Mau jalan-jalan\nke mana hari ini?',
                            style: h.AppTheme.serif(
                              size: 30,
                              color: h.AppColors.warmIvory,
                              height: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ha.FadeSlideIn(
                          delay: const Duration(milliseconds: 360),
                          child: Text(
                            'Temukan tempat, rasa, dan budaya khas Kepulauan Riau.',
                            style: h.AppTheme.sans(
                              size: 12,
                              color: h.alphaColor(h.AppColors.warmIvory, 0.9),
                              height: 1.45,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ha.FadeSlideIn(
                          delay: const Duration(milliseconds: 460),
                          child: ha.PressScale(
                            scale: 0.98,
                            child: Material(
                              color: h.AppColors.warmIvory,
                              borderRadius: BorderRadius.circular(15),
                              child: InkWell(
                                onTap: () => context.push('/cari'),
                                borderRadius: BorderRadius.circular(15),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 13),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.search_rounded,
                                        color: h.AppColors.emerald,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Cari destinasi, kuliner, atau event',
                                          style: h.AppTheme.sans(
                                            size: 12.5,
                                            color: h.AppColors.muted,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: h.AppColors.antiqueGold,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    for (var i = 0; i < Kategori.values.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _CategoryTile(
                          index: i,
                          kategori: Kategori.values[i],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                hc.HeritageCard(
                  enterIndex: 4,
                  color: h.AppColors.darkGreen,
                  borderColor: h.AppColors.antiqueGold,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      const ha.Pulse(
                        maxScale: 1.2,
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: h.AppColors.lightGold,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Susun Itinerary Otomatis',
                              style: h.AppTheme.serif(
                                size: 15.5,
                                color: h.AppColors.warmIvory,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Sesuaikan durasi, minat, dan anggaran Anda.',
                              style: h.AppTheme.sans(
                                size: 11.5,
                                color: h.AppColors.paleGold,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      hc.GoldButton(
                        label: 'Mulai',
                        fullWidth: false,
                        onPressed: () => context.go('/rencana'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                hc.SectionHeader(title: 'Populer minggu ini'),
                const SizedBox(height: 10),
                const _PopularSection(),
                const HomeExtraSections(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.index, required this.kategori});

  final int index;
  final Kategori kategori;

  @override
  Widget build(BuildContext context) {
    return hc.HeritageCard(
      enterIndex: index,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      onTap: () => context.push('/kategori/${kategori.name}'),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [h.AppColors.softEmerald, h.AppColors.paleGold],
              ),
              border: Border.all(
                color: h.alphaColor(h.AppColors.antiqueGold, 0.7),
                width: 1.2,
              ),
            ),
            child: Icon(
              _kategoriIcon(kategori),
              color: h.AppColors.emerald,
              size: 21,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _kategoriLabel(kategori),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: h.AppTheme.sans(
              size: 10.5,
              weight: FontWeight.w700,
              color: h.AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularSection extends StatelessWidget {
  const _PopularSection();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoryListViewModel>();
    switch (vm.status) {
      case LoadStatus.loading:
        return const _PopularSkeleton();
      case LoadStatus.error:
        return SizedBox(
          height: 220,
          child: ErrorView(
            message: 'Gagal memuat destinasi populer.',
            onRetry: vm.retry,
          ),
        );
      case LoadStatus.empty:
        return const SizedBox(
          height: 220,
          child: EmptyView(message: 'Belum ada destinasi populer.'),
        );
      case LoadStatus.ready:
        final list = popularItems(vm.all);
        return SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final item = list[i];
              return ha.FadeSlideIn(
                delay: ha.staggerDelay(i, stepMs: 80, maxSteps: 5),
                offset: const Offset(40, 0),
                child: _PopularHeritageCard(
                  item: item,
                  onTap: () => context.push('/item/${item.id}'),
                ),
              );
            },
          ),
        );
    }
  }
}

class _PopularHeritageCard extends StatelessWidget {
  const _PopularHeritageCard({required this.item, required this.onTap});

  final Item item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      child: hc.HeritageCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ItemPhoto(foto: item.foto, width: 190, height: 108, radius: 0),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: h.alphaColor(h.AppColors.deepNight, 0.78),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _kategoriLabel(item.kategori),
                      style: h.AppTheme.sans(
                        size: 10,
                        weight: FontWeight.w700,
                        color: h.AppColors.warmIvory,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: h.AppTheme.sans(
                      size: 13,
                      weight: FontWeight.w700,
                      color: h.AppColors.darkGreen,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (item.ratingCount > 0) ...[
                        hc.RatingBadge(
                          rating: item.ratingAvg,
                          count: item.ratingCount,
                        ),
                      ] else
                        Text(
                          'Belum ada nilai',
                          style: h.AppTheme.sans(
                            size: 10.5,
                            color: h.AppColors.muted,
                          ),
                        ),
                      const Spacer(),
                      OpenBadge(
                        jamBuka: item.jamBuka,
                        jamTutup: item.jamTutup,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularSkeleton extends StatelessWidget {
  const _PopularSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 2,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, _) => Container(
          width: 190,
          decoration: BoxDecoration(
            color: h.AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: h.AppColors.ivoryBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 108,
                decoration: const BoxDecoration(
                  color: h.AppColors.softEmerald,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 140,
                      height: 12,
                      decoration: BoxDecoration(
                        color: h.AppColors.ivoryBorder,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 80,
                      height: 10,
                      decoration: BoxDecoration(
                        color: h.AppColors.ivoryBorder,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}