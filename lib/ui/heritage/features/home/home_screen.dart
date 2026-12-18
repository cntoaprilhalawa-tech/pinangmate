import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/animations.dart';
import '../../shared/common.dart';
import '../../shared/motifs.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();
    final List<Item> active = store.activeItems;
    final List<Item> wisata =
        active.where((i) => i.kategori == Kategori.wisata).toList();
    final List<Item> events = active
        .where((i) => i.kategori == Kategori.event)
        .toList()
      ..sort((a, b) =>
          (a.eventStatus?.index ?? 9).compareTo(b.eventStatus?.index ?? 9));
    final List<Item> kuliner =
        active.where((i) => i.kategori == Kategori.kuliner).toList();
    final List<Item> penginapan =
        active.where((i) => i.kategori == Kategori.penginapan).toList();

    final String sapaan =
        store.user.isLoggedIn ? store.user.nama.split(' ').first : 'Sahabat';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const SizedBox(
                  height: 352,
                  width: double.infinity,
                  child: KenBurns(
                    child: AssetImageBox(
                      path: 'assets/images/hero_banner.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Container(
                  height: 352,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        alphaColor(AppColors.deepNight, 0.62),
                        alphaColor(AppColors.darkGreen, 0.24),
                        alphaColor(AppColors.deepNight, 0.90),
                      ],
                      stops: const [0, 0.42, 1],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: SongketPatternPainter(
                        color: alphaColor(AppColors.lightGold, 0.10),
                        step: 44,
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: PucukRebungBorder(
                    height: 10,
                    innerColor: AppColors.warmIvory,
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeSlideIn(
                          offset: const Offset(0, -14),
                          child: Row(
                          children: [
                            const PinangMateCrest(size: 36, animated: true),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Assalamu’alaikum, $sapaan',
                                    style: AppTheme.sans(
                                      size: 11.5,
                                      color: AppColors.paleGold,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'PINANGMATE',
                                    style: AppTheme.sans(
                                      size: 15,
                                      color: AppColors.warmIvory,
                                      weight: FontWeight.w800,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _HeaderIconBtn(
                              icon: Icons.favorite_border_rounded,
                              onTap: () => context.push('/favorites'),
                            ),
                            const SizedBox(width: 8),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                _HeaderIconBtn(
                                  icon: Icons.notifications_outlined,
                                  onTap: () => context.push('/notifications'),
                                ),
                                if (store.unreadNotificationCount > 0)
                                  Positioned(
                                    right: -2,
                                    top: -2,
                                    child: Pulse(
                                      maxScale: 1.22,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: AppColors.antiqueGold,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '${store.unreadNotificationCount}',
                                          style: AppTheme.sans(
                                            size: 9.5,
                                            weight: FontWeight.w800,
                                            color: AppColors.deepNight,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        ),
                        const SizedBox(height: 35),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 150),
                          child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: alphaColor(AppColors.antiqueGold, 0.18),
                            border: Border.all(
                                color: alphaColor(AppColors.lightGold, 0.65)),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            'JELAJAHI KEPULAUAN RIAU',
                            style: AppTheme.sans(
                              size: 9.5,
                              color: AppColors.paleGold,
                              weight: FontWeight.w800,
                              letterSpacing: 1.25,
                            ),
                          ),
                        ),
                        ),
                        const SizedBox(height: 12),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 280),
                          duration: const Duration(milliseconds: 650),
                          child: Text(
                            'Cerita indah\ndari tanah Melayu.',
                            style: AppTheme.serif(
                              size: 31,
                              color: AppColors.warmIvory,
                              height: 1.08,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 400),
                          child: Text(
                            'Temukan tempat, rasa, dan budaya khas Kepulauan Riau.',
                            style: AppTheme.sans(
                              size: 12,
                              color: alphaColor(AppColors.warmIvory, 0.9),
                              height: 1.45,
                            ),
                          ),
                        ),
                        const SizedBox(height: 19),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 520),
                          child: PressScale(
                            scale: 0.98,
                            child: Material(
                          color: AppColors.warmIvory,
                          borderRadius: BorderRadius.circular(15),
                          child: InkWell(
                            onTap: () => context.go('/explore'),
                            borderRadius: BorderRadius.circular(15),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 13),
                              child: Row(
                                children: [
                                  const Icon(Icons.search_rounded,
                                      color: AppColors.emerald, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Cari destinasi, kuliner, atau event',
                                      style: AppTheme.sans(
                                          size: 12.5, color: AppColors.muted),
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_rounded,
                                      color: AppColors.antiqueGold, size: 18),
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
                // 4 Kategori Utama
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: Kategori.values.map((kat) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _CategoryTile(
                          index: Kategori.values.indexOf(kat),
                          kategori: kat,
                          onTap: () =>
                              context.go('/explore?kategori=${kat.kode}'),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Quick Actions Strip
                HeritageCard(
                  enterIndex: 4,
                  color: AppColors.darkGreen,
                  borderColor: AppColors.antiqueGold,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      const Pulse(
                        maxScale: 1.2,
                        child: Icon(Icons.auto_awesome_rounded,
                            color: AppColors.lightGold, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Susun Itinerary Otomatis',
                              style: AppTheme.serif(
                                  size: 15.5, color: AppColors.warmIvory),
                            ),
                            Text(
                              'Sesuaikan durasi, minat, dan anggaran Anda.',
                              style: AppTheme.sans(
                                  size: 11.5, color: AppColors.paleGold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ShimmerSweep(
                        child: GoldButton(
                          label: 'Mulai',
                          fullWidth: false,
                          onPressed: () => context.go('/itinerary'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Kurasi Destinasi Heritage
                SectionHeader(
                  title: 'Destinasi Unggulan',
                  actionLabel: 'Lihat Semua',
                  onAction: () => context.go('/explore?kategori=wisata'),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 238,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: wisata.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, index) {
                      final Item item = wisata[index];
                      return FadeSlideIn(
                        delay: staggerDelay(index, stepMs: 90, maxSteps: 5) +
                            const Duration(milliseconds: 200),
                        offset: const Offset(44, 0),
                        duration: const Duration(milliseconds: 600),
                        child: _FeaturedDestinationCard(
                          item: item,
                          isFav: store.isFavorite(item.id),
                          onFav: () => store.toggleFavorite(item.id),
                          onTap: () => context.push('/item/${item.id}'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),

                // Event Budaya Melayu
                SectionHeader(
                  title: 'Kalender Budaya Kepri',
                  actionLabel: 'Semua Event',
                  onAction: () => context.go('/explore?kategori=event'),
                ),
                const SizedBox(height: 10),
                ...events.take(3).map((ev) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: HeritageCard(
                        enterIndex: events.indexOf(ev),
                        padding: const EdgeInsets.all(10),
                        onTap: () => context.push('/item/${ev.id}'),
                        child: Row(
                          children: [
                            AssetImageBox(
                              path: ev.foto,
                              width: 82,
                              height: 82,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (ev.eventStatus != null)
                                    EventStatusBadge(status: ev.eventStatus!),
                                  const SizedBox(height: 5),
                                  Text(
                                    ev.nama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.sans(
                                        size: 14.5,
                                        weight: FontWeight.w700,
                                        color: AppColors.darkGreen),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatRentangTanggal(
                                        ev.tanggalMulai, ev.tanggalSelesai),
                                    style: AppTheme.sans(
                                        size: 12,
                                        color: AppColors.emerald,
                                        weight: FontWeight.w600),
                                  ),
                                  Text(
                                    ev.alamat,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.sans(
                                        size: 11.5, color: AppColors.muted),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                color: AppColors.antiqueGold),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 14),

                // Kuliner Khas Melayu
                SectionHeader(
                  title: 'Citarasa Melayu & Seafood',
                  actionLabel: 'Jelajah Kuliner',
                  onAction: () => context.go('/explore?kategori=kuliner'),
                ),
                const SizedBox(height: 10),
                ...kuliner.map((k) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _HorizontalItemTile(
                        index: kuliner.indexOf(k),
                        item: k,
                        onTap: () => context.push('/item/${k.id}'),
                      ),
                    )),
                const SizedBox(height: 14),

                // Penginapan Pilihan
                SectionHeader(
                  title: 'Penginapan Pilihan',
                  actionLabel: 'Lihat',
                  onAction: () => context.go('/explore?kategori=penginapan'),
                ),
                const SizedBox(height: 10),
                ...penginapan.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _HorizontalItemTile(
                        index: penginapan.indexOf(p),
                        item: p,
                        priceSuffix: '/malam',
                        onTap: () => context.push('/item/${p.id}'),
                      ),
                    )),
                const MalayArchDivider(verticalPadding: 14),
                Center(
                  child: TextButton.icon(
                    onPressed: () => context.push('/admin'),
                    icon: const Icon(Icons.admin_panel_settings_outlined,
                        size: 18),
                    label: const Text('Buka Panel Admin Demo (CRUD Lokal)'),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.88,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: alphaColor(AppColors.deepNight, 0.45),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: alphaColor(AppColors.lightGold, 0.5)),
          ),
          child: Icon(icon, size: 20, color: AppColors.warmIvory),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final int index;
  final Kategori kategori;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.index,
    required this.kategori,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HeritageCard(
      enterIndex: index,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
      color: AppColors.white,
      borderColor: alphaColor(AppColors.ivoryBorder, 0.72),
      onTap: onTap,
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
                colors: [AppColors.softEmerald, AppColors.paleGold],
              ),
              border: Border.all(
                  color: alphaColor(AppColors.antiqueGold, 0.7), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: alphaColor(AppColors.antiqueGold, 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(kategori.icon, color: AppColors.emerald, size: 21),
          ),
          const SizedBox(height: 6),
          Text(
            kategori.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.sans(
                size: 10.5,
                weight: FontWeight.w700,
                color: AppColors.darkGreen),
          ),
        ],
      ),
    );
  }
}

class _FeaturedDestinationCard extends StatelessWidget {
  final Item item;
  final bool isFav;
  final VoidCallback onFav;
  final VoidCallback onTap;

  const _FeaturedDestinationCard({
    required this.item,
    required this.isFav,
    required this.onFav,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 224,
      child: HeritageCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AssetImageBox(
                    path: item.foto, height: 132, width: double.infinity),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          alphaColor(AppColors.deepNight, 0.5),
                        ],
                        stops: const [0.55, 1],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: CategoryBadge(kategori: item.kategori, onDark: true),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: InkWell(
                    onTap: onFav,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: alphaColor(AppColors.deepNight, 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: HeartIcon(active: isFav, size: 17),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.sans(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: AppColors.darkGreen),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 13, color: AppColors.antiqueGold),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          item.alamat,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppTheme.sans(size: 11, color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      RatingBadge(rating: item.rating),
                      const Spacer(),
                      Text(
                        formatPrice(item.harga),
                        style: AppTheme.sans(
                            size: 12,
                            weight: FontWeight.w700,
                            color: AppColors.emerald),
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

class _HorizontalItemTile extends StatelessWidget {
  final int index;
  final Item item;
  final String priceSuffix;
  final VoidCallback onTap;

  const _HorizontalItemTile({
    required this.index,
    required this.item,
    this.priceSuffix = '',
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HeritageCard(
      enterIndex: index,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Row(
        children: [
          AssetImageBox(
            path: item.foto,
            width: 78,
            height: 78,
            borderRadius: BorderRadius.circular(12),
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
                  style: AppTheme.sans(
                      size: 14,
                      weight: FontWeight.w700,
                      color: AppColors.darkGreen),
                ),
                const SizedBox(height: 3),
                Text(
                  item.alamat,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sans(size: 11.5, color: AppColors.muted),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    RatingBadge(rating: item.rating),
                    const SizedBox(width: 6),
                    OpenBadge(isOpen: item.isOpenNow),
                    const Spacer(),
                    Text(
                      formatPrice(item.harga, suffix: priceSuffix),
                      style: AppTheme.sans(
                          size: 11.5,
                          weight: FontWeight.w700,
                          color: AppColors.emerald),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
