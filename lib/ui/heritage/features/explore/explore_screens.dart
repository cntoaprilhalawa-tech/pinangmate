import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/open_hours.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/animations.dart';
import '../../shared/common.dart';
import '../../shared/motifs.dart';

class ExploreScreen extends StatefulWidget {
  final String? initialKategori;

  const ExploreScreen({super.key, this.initialKategori});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  Kategori? _selectedKategori;
  String _sortBy = 'populer';

  @override
  void initState() {
    super.initState();
    if (widget.initialKategori != null && widget.initialKategori!.isNotEmpty) {
      _selectedKategori = KategoriX.fromKode(widget.initialKategori);
    }
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialKategori != oldWidget.initialKategori) {
      setState(() {
        _selectedKategori = (widget.initialKategori != null &&
                widget.initialKategori!.isNotEmpty)
            ? KategoriX.fromKode(widget.initialKategori)
            : null;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();
    final String query = _searchCtrl.text.trim().toLowerCase();

    List<Item> filtered = store.activeItems.where((item) {
      final bool matchKat =
          _selectedKategori == null || item.kategori == _selectedKategori;
      final bool matchQuery = query.isEmpty ||
          item.nama.toLowerCase().contains(query) ||
          item.alamat.toLowerCase().contains(query) ||
          item.deskripsi.toLowerCase().contains(query) ||
          item.tag.any((t) => t.toLowerCase().contains(query));
      final bool matchOpen = _sortBy != 'buka' || item.isOpenNow;
      return matchKat && matchQuery && matchOpen;
    }).toList();

    if (_sortBy == 'rating') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_sortBy == 'murah') {
      filtered.sort((a, b) => a.harga.compareTo(b.harga));
    } else {
      filtered.sort((a, b) => b.ratingCount.compareTo(a.ratingCount));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jelajah Kepulauan Riau'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort_rounded),
            tooltip: 'Urutkan',
            onSelected: (v) => setState(() => _sortBy = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'populer', child: Text('Terpopuler')),
              PopupMenuItem(value: 'rating', child: Text('Rating Tertinggi')),
              PopupMenuItem(value: 'murah', child: Text('Harga Termurah')),
              PopupMenuItem(value: 'buka', child: Text('Hanya Buka Sekarang')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
            child: FadeSlideIn(
              offset: const Offset(0, -14),
              child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari destinasi, kuliner, event, atau tag...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.emerald,
                ),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
              ),
            ),
            ),
          ),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            offset: const Offset(24, 0),
            child: SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              children: [
                _FilterChipBtn(
                  label: 'Semua',
                  selected: _selectedKategori == null,
                  onTap: () => setState(() => _selectedKategori = null),
                ),
                const SizedBox(width: 8),
                ...Kategori.values.map(
                  (kat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterChipBtn(
                      label: kat.label,
                      icon: kat.icon,
                      selected: _selectedKategori == kat,
                      onTap: () => setState(() => _selectedKategori = kat),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Row(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.4),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    '${filtered.length} hasil ditemukan',
                    key: ValueKey<int>(filtered.length),
                    style: AppTheme.sans(
                      size: 12,
                      color: AppColors.muted,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Urut: ${_sortLabel(_sortBy)}',
                  style: AppTheme.sans(
                    size: 12,
                    color: AppColors.emerald,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.travel_explore_rounded,
                    title: 'Belum ada yang cocok',
                    subtitle:
                        'Coba ubah kata kunci pencarian atau pilih kategori lain.',
                    actionLabel: 'Reset Filter',
                    onAction: () {
                      _searchCtrl.clear();
                      setState(() {
                        _selectedKategori = null;
                        _sortBy = 'populer';
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, idx) {
                      final Item item = filtered[idx];
                      return FadeSlideIn(
                        key: ValueKey<String>('explore-${item.id}'),
                        delay: staggerDelay(idx, stepMs: 60, maxSteps: 7),
                        child: PressScale(
                          scale: 0.98,
                          child: _ExploreItemCard(
                            item: item,
                            isFavorite: store.isFavorite(item.id),
                            onTap: () => context.push('/item/${item.id}'),
                            onFavorite: () => store.toggleFavorite(item.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _sortLabel(String key) {
    switch (key) {
      case 'rating':
        return 'Rating';
      case 'murah':
        return 'Termurah';
      case 'buka':
        return 'Buka Sekarang';
      default:
        return 'Populer';
    }
  }
}

class _ExploreItemCard extends StatelessWidget {
  final Item item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  const _ExploreItemCard({
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.ivoryBorder.withAlpha(190),
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 116,
                height: 164,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: AssetImageBox(
                        path: item.foto,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: alphaColor(AppColors.deepNight, 0.84),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.kategori.icon,
                              size: 11,
                              color: AppColors.lightGold,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.kategori.label,
                              style: AppTheme.sans(
                                size: 9.5,
                                weight: FontWeight.w700,
                                color: AppColors.warmIvory,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Material(
                        color: alphaColor(AppColors.deepNight, 0.72),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onFavorite,
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child: HeartIcon(
                              active: isFavorite,
                              size: 15,
                              inactiveColor: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (item.eventStatus != null)
                      Positioned(
                        left: 6,
                        right: 6,
                        bottom: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: alphaColor(
                              AppColors.deepNight,
                              0.84,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.eventStatus!.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppTheme.sans(
                              size: 9,
                              weight: FontWeight.w700,
                              color: AppColors.lightGold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.nama,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.serif(
                              size: 16,
                              color: AppColors.darkGreen,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.antiqueGold,
                        ),
                        Text(
                          item.rating.toStringAsFixed(1),
                          style: AppTheme.sans(
                            size: 11,
                            weight: FontWeight.w800,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.alamat,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.sans(
                              size: 10.5,
                              color: AppColors.muted,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.deskripsi,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.sans(
                        size: 11,
                        color: AppColors.ink,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 1,
                      color: AppColors.ivoryBorder.withAlpha(180),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          item.isOpenNow
                              ? Icons.access_time_rounded
                              : Icons.schedule_rounded,
                          size: 13,
                          color: item.isOpenNow
                              ? AppColors.success
                              : AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.isOpenNow ? 'Buka sekarang' : item.jamLabel,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.sans(
                              size: 10,
                              weight: FontWeight.w600,
                              color: item.isOpenNow
                                  ? AppColors.success
                                  : AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatPrice(
                        item.harga,
                        suffix:
                            item.kategori == Kategori.penginapan ? '/mlm' : '',
                      ),
                      style: AppTheme.sans(
                        size: 13,
                        weight: FontWeight.w800,
                        color: AppColors.emerald,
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

class _FilterChipBtn extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipBtn({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.emerald : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.antiqueGold : AppColors.ivoryBorder,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? AppColors.lightGold : AppColors.emerald,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: AppTheme.sans(
                size: 12.5,
                weight: FontWeight.w600,
                color: selected ? AppColors.warmIvory : AppColors.darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailScreen extends StatelessWidget {
  final String itemId;

  const DetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();
    final Item? item = store.getItemById(itemId);

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail')),
        body: EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: 'Data tidak ditemukan',
          subtitle: 'Item mungkin sudah dihapus dari mode pengujian.',
          actionLabel: 'Kembali',
          onAction: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
      );
    }

    final bool fav = store.isFavorite(item.id);
    final int? myRating = store.userRatingFor(item.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 270,
            pinned: true,
            backgroundColor: AppColors.darkGreen,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: alphaColor(
                  AppColors.deepNight,
                  0.65,
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.warmIvory,
                    size: 20,
                  ),
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/home'),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: alphaColor(
                    AppColors.deepNight,
                    0.65,
                  ),
                  child: IconButton(
                    icon: HeartIcon(active: fav, size: 20),
                    onPressed: () {
                      store.toggleFavorite(item.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            fav
                                ? 'Dihapus dari favorit.'
                                : 'Ditambahkan ke favorit.',
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  KenBurns(
                    endScale: 1.08,
                    child: AssetImageBox(path: item.foto, fit: BoxFit.cover),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          alphaColor(AppColors.deepNight, 0.25),
                          Colors.transparent,
                          alphaColor(AppColors.deepNight, 0.65),
                        ],
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: PucukRebungBorder(height: 10),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                FadeSlideIn(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      CategoryBadge(kategori: item.kategori),
                      OpenBadge(isOpen: item.isOpenNow),
                      if (item.eventStatus != null)
                        EventStatusBadge(status: item.eventStatus!),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 90),
                  child: Text(
                    item.nama,
                    style: AppTheme.serif(
                      size: 26,
                      color: AppColors.darkGreen,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    RatingBadge(
                      rating: item.rating,
                      count: item.ratingCount,
                    ),
                    const Spacer(),
                    Text(
                      formatPrice(
                        item.harga,
                        suffix: item.kategori == Kategori.penginapan
                            ? ' / malam'
                            : '',
                      ),
                      style: AppTheme.serif(
                        size: 20,
                        color: AppColors.emerald,
                      ),
                    ),
                  ],
                ),
                const MalayArchDivider(verticalPadding: 14),
                Text(
                  'Tentang Lokasi',
                  style: AppTheme.serif(size: 17.5),
                ),
                const SizedBox(height: 6),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 220),
                  child: Text(
                    item.deskripsi,
                    style: AppTheme.sans(
                      size: 13.5,
                      color: AppColors.ink,
                      height: 1.55,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (item.tag.isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: item.tag.map((t) {
                      return FadeSlideIn(
                        delay: Duration(
                          milliseconds:
                          (280 + 50 * item.tag.indexOf(t).clamp(0, 8)).toInt()),
                        offset: const Offset(0, 10),
                        scaleFrom: 0.85,
                        child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.ivoryBorder,
                          ),
                        ),
                        child: Text(
                          '#$t',
                          style: AppTheme.sans(
                            size: 11.5,
                            color: AppColors.emerald,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                ],
                HeritageCard(
                  enterIndex: 2,
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.schedule_rounded,
                        label: 'Jam Operasional',
                        value:
                            '${OpenHours.statusLabel(item.jamBuka, item.jamTutup)} · ${item.jamLabel}',
                      ),
                      if (item.kategori == Kategori.event &&
                          item.tanggalMulai != null) ...[
                        const Divider(height: 18),
                        _InfoRow(
                          icon: Icons.calendar_today_rounded,
                          label: 'Jadwal Event',
                          value: formatRentangTanggal(
                            item.tanggalMulai,
                            item.tanggalSelesai,
                          ),
                        ),
                      ],
                      const Divider(height: 18),
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Alamat',
                        value: item.alamat,
                      ),
                      const Divider(height: 18),
                      _InfoRow(
                        icon: Icons.call_outlined,
                        label: 'Kontak',
                        value: item.kontak,
                      ),
                      const Divider(height: 18),
                      _InfoRow(
                        icon: Icons.verified_outlined,
                        label: 'Sumber Data',
                        value: item.sumber,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                HeritageCard(
                  enterIndex: 3,
                  padding: EdgeInsets.zero,
                  onTap: () => context.go('/map?focus=${item.id}'),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          const AssetImageBox(
                            path: 'assets/images/peta_kepri.jpg',
                            height: 130,
                            width: double.infinity,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: alphaColor(
                                AppColors.darkGreen,
                                0.88,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.lightGold,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_pin,
                                  color: AppColors.lightGold,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Lihat di Peta Simulasi',
                                  style: AppTheme.sans(
                                    size: 12.5,
                                    weight: FontWeight.w700,
                                    color: AppColors.warmIvory,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          'Koordinat: ${item.lat.toStringAsFixed(4)}, ${item.lng.toStringAsFixed(4)}',
                          style: AppTheme.sans(
                            size: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                HeritageCard(
                  enterIndex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Beri Penilaian Anda',
                        style: AppTheme.serif(size: 16.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        myRating == null
                            ? 'Ketuk bintang untuk mencoba simulasi rating lokal.'
                            : 'Anda memberi $myRating bintang. Ketuk ulang untuk mengubah.',
                        style: AppTheme.sans(
                          size: 12,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(5, (i) {
                          final int star = i + 1;
                          final bool filled =
                              myRating != null && star <= myRating;
                          return IconButton(
                            onPressed: () {
                              store.submitRating(item.id, star);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Terima kasih! Rating $star bintang disimpan.',
                                  ),
                                ),
                              );
                            },
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 360),
                              switchInCurve: Curves.elasticOut,
                              transitionBuilder: (child, anim) =>
                                  ScaleTransition(scale: anim, child: child),
                              child: Icon(
                                filled
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                key: ValueKey<bool>(filled),
                                size: 30,
                                color: AppColors.antiqueGold,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => store.toggleFavorite(item.id),
                        icon: Icon(
                          fav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 18,
                        ),
                        label: Text(
                          fav ? 'Difavoritkan' : 'Favoritkan',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GoldButton(
                        label: 'Buat Itinerary',
                        icon: Icons.event_note_rounded,
                        onPressed: () => context.go('/itinerary'),
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppColors.emerald),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTheme.sans(
                  size: 11.5,
                  color: AppColors.muted,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTheme.sans(
                  size: 13,
                  color: AppColors.ink,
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

class MapScreen extends StatefulWidget {
  final String? focusItemId;

  const MapScreen({super.key, this.focusItemId});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Kategori? _filter;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.focusItemId;
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusItemId != oldWidget.focusItemId &&
        widget.focusItemId != null) {
      setState(() => _selectedId = widget.focusItemId);
    }
  }

  Offset _project(Item item, double w, double h) {
    const double minLat = 0.87;
    const double maxLat = 1.21;
    const double minLng = 104.26;
    const double maxLng = 104.70;

    final double nx =
        ((item.lng - minLng) / (maxLng - minLng)).clamp(0.08, 0.92);
    final double ny =
        (1 - (item.lat - minLat) / (maxLat - minLat)).clamp(0.10, 0.88);

    return Offset(nx * w, ny * h);
  }

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();
    final List<Item> items = store.activeItems
        .where((i) => _filter == null || i.kategori == _filter)
        .toList();

    Item? selected;
    if (_selectedId != null) {
      for (final item in items) {
        if (item.id == _selectedId) {
          selected = item;
          break;
        }
      }
    }
    selected ??= items.isNotEmpty ? items.first : null;

    const double mapW = 900;
    const double mapH = 675;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jelajahi Peta'),
        actions: [
          IconButton(
            tooltip: 'Tampilkan semua kategori',
            onPressed: () => setState(() {
              _filter = null;
              if (store.activeItems.isNotEmpty) {
                _selectedId = store.activeItems.first.id;
              }
            }),
            icon: const Icon(Icons.layers_outlined),
          ),
        ],
      ),
      body: Container(
        color: AppColors.warmIvory,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PucukRebungBorder(height: 6, flip: true),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Temukan tempat menarik',
                          style: AppTheme.serif(
                            size: 19,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Peta simulasi destinasi Kepulauan Riau',
                          style: AppTheme.sans(
                            size: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softEmerald,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.place_rounded,
                          size: 15,
                          color: AppColors.emerald,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${items.length} lokasi',
                          style: AppTheme.sans(
                            size: 11,
                            weight: FontWeight.w700,
                            color: AppColors.emerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 43,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 3,
                ),
                children: [
                  _FilterChipBtn(
                    label: 'Semua',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  const SizedBox(width: 8),
                  ...Kategori.values.map(
                    (kat) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _FilterChipBtn(
                        label: kat.label,
                        icon: kat.icon,
                        selected: _filter == kat,
                        onTap: () => setState(() => _filter = kat),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.seaTeal,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.ivoryBorder,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: alphaColor(
                              AppColors.deepNight,
                              0.10,
                            ),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: InteractiveViewer(
                        minScale: 0.8,
                        maxScale: 3.0,
                        constrained: false,
                        boundaryMargin: const EdgeInsets.all(80),
                        child: SizedBox(
                          width: mapW,
                          height: mapH,
                          child: Stack(
                            children: [
                              const AssetImageBox(
                                path: 'assets/images/peta_kepri.jpg',
                                width: mapW,
                                height: mapH,
                                fit: BoxFit.cover,
                              ),
                              ...items.map((item) {
                                final Offset pos = _project(item, mapW, mapH);
                                final bool isSel = selected?.id == item.id;

                                return Positioned(
                                  left: (pos.dx - (isSel ? 23 : 17))
                                      .clamp(0.0, mapW - 110),
                                  top: (pos.dy - (isSel ? 48 : 37))
                                      .clamp(0.0, mapH - 65),
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () => _selectedId = item.id,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 180,
                                          ),
                                          width: isSel ? 46 : 35,
                                          height: isSel ? 46 : 35,
                                          decoration: BoxDecoration(
                                            color: isSel
                                                ? AppColors.antiqueGold
                                                : AppColors.darkGreen,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.warmIvory,
                                              width: isSel ? 3 : 2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: alphaColor(
                                                  AppColors.deepNight,
                                                  0.35,
                                                ),
                                                blurRadius: 9,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            item.kategori.icon,
                                            size: isSel ? 22 : 17,
                                            color: isSel
                                                ? AppColors.deepNight
                                                : AppColors.lightGold,
                                          ),
                                        ),
                                        if (isSel) ...[
                                          Container(
                                            width: 3,
                                            height: 7,
                                            margin: const EdgeInsets.only(
                                              left: 21,
                                            ),
                                            color: AppColors.antiqueGold,
                                          ),
                                          Container(
                                            constraints: const BoxConstraints(
                                              maxWidth: 130,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.deepNight,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: AppColors.lightGold,
                                                width: 0.8,
                                              ),
                                            ),
                                            child: Text(
                                              item.nama,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTheme.sans(
                                                size: 10,
                                                weight: FontWeight.w700,
                                                color: AppColors.warmIvory,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    right: 22,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmIvory.withAlpha(235),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.zoom_in_rounded,
                            size: 15,
                            color: AppColors.emerald,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Cubit untuk zoom',
                            style: AppTheme.sans(
                              size: 10,
                              weight: FontWeight.w600,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (selected != null)
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 24,
                      child: Material(
                        color: AppColors.warmIvory,
                        elevation: 8,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => context.push('/item/${selected!.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(11),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: AssetImageBox(
                                    path: selected.foto,
                                    width: 78,
                                    height: 78,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CategoryBadge(
                                        kategori: selected.kategori,
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        selected.nama,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.sans(
                                          size: 14,
                                          weight: FontWeight.w800,
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        selected.alamat,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.sans(
                                          size: 11,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          RatingBadge(
                                            rating: selected.rating,
                                          ),
                                          const Spacer(),
                                          Text(
                                            'Lihat detail',
                                            style: AppTheme.sans(
                                              size: 11,
                                              weight: FontWeight.w800,
                                              color: AppColors.emerald,
                                            ),
                                          ),
                                          const SizedBox(width: 3),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 14,
                                            color: AppColors.emerald,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (selected == null)
                    const Center(
                      child: Text(
                        'Belum ada lokasi untuk kategori ini',
                      ),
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
