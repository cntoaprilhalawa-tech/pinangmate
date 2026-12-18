import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../../data/repositories/plan_repository.dart';
import '../core/formatters.dart';
import '../core/item_card.dart' show EventBadge, ItemPhoto, OpenBadge;
import '../core/item_labels.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/common.dart' as hc;

class HomeExtraSections extends StatefulWidget {
  const HomeExtraSections({super.key});

  @override
  State<HomeExtraSections> createState() => _HomeExtraSectionsState();
}

class _HomeExtraSectionsState extends State<HomeExtraSections> {
  late Future<List<Item>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<PlanRepository>().ambilSemuaAktif();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Item>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const _SkeletonSections();
        }
        final items = snap.data ?? const <Item>[];
        if (items.isEmpty) return const SizedBox.shrink();

        List<Item> by(Kategori k) =>
            items.where((i) => i.kategori == k).take(3).toList();

        final events = by(Kategori.event);
        final kuliner = by(Kategori.kuliner);
        final penginapan = by(Kategori.penginapan);

        if (events.isEmpty && kuliner.isEmpty && penginapan.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            if (events.isNotEmpty)
              _Section(
                title: 'Kalender Budaya Kepri',
                actionLabel: 'Semua Event',
                onAction: () => context.push('/kategori/event'),
                children: events
                    .map((e) => _MiniTile(item: e, event: true))
                    .toList(),
              ),
            if (kuliner.isNotEmpty)
              _Section(
                title: 'Citarasa Melayu & Seafood',
                actionLabel: 'Jelajah Kuliner',
                onAction: () => context.push('/kategori/kuliner'),
                children: kuliner
                    .map((e) => _MiniTile(item: e))
                    .toList(),
              ),
            if (penginapan.isNotEmpty)
              _Section(
                title: 'Penginapan Pilihan',
                actionLabel: 'Lihat',
                onAction: () => context.push('/kategori/penginapan'),
                children: penginapan
                    .map((e) => _MiniTile(item: e))
                    .toList(),
              ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.children,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          hc.SectionHeader(
            title: title,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
          const SizedBox(height: 10),
          for (final c in children)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: c,
            ),
        ],
      ),
    );
  }
}

class _MiniTile extends StatelessWidget {
  const _MiniTile({required this.item, this.event = false});

  final Item item;
  final bool event;

  @override
  Widget build(BuildContext context) {
    final harga = hargaLabel(item);
    return hc.HeritageCard(
      padding: const EdgeInsets.all(10),
      onTap: () => context.push('/item/${item.id}'),
      child: Row(
        children: [
          ItemPhoto(
            foto: item.foto,
            width: 78,
            height: 78,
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
                  event
                      ? (tanggalLabel(item) ?? item.alamat ?? '')
                      : (item.alamat ?? ''),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: h.AppTheme.sans(
                    size: 11.5,
                    color: h.AppColors.muted,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          if (item.ratingCount > 0) ...[
                            const Icon(
                              Icons.star_rounded,
                              size: 15,
                              color: h.AppColors.antiqueGold,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                formatRating(item.ratingAvg, item.ratingCount),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: h.AppTheme.sans(
                                  size: 11,
                                  weight: FontWeight.w700,
                                  color: h.AppColors.darkGreen,
                                ),
                              ),
                            ),
                          ] else
                            Flexible(
                              child: Text(
                                'Belum ada nilai',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: h.AppTheme.sans(
                                  size: 11,
                                  color: h.AppColors.muted,
                                ),
                              ),
                            ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: event
                                ? EventBadge(item: item)
                                : OpenBadge(
                                    jamBuka: item.jamBuka,
                                    jamTutup: item.jamTutup,
                                  ),
                          ),
                        ],
                      ),
                    ),
                    if (harga != null) ...[
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 130),
                        child: Text(
                          harga,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: h.AppTheme.sans(
                            size: 11.5,
                            weight: FontWeight.w700,
                            color: h.AppColors.emerald,
                          ),
                        ),
                      ),
                    ],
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

class _SkeletonSections extends StatelessWidget {
  const _SkeletonSections();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _SkeletonSection(title: 'Kalender Budaya Kepri'),
        _SkeletonSection(title: 'Citarasa Melayu & Seafood'),
      ],
    );
  }
}

class _SkeletonSection extends StatelessWidget {
  const _SkeletonSection({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              title,
              style: h.AppTheme.serif(
                size: 19,
                color: h.AppColors.darkGreen.withValues(alpha: 0.35),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: _SkeletonCard(),
          ),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: h.AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: h.AppColors.ivoryBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: h.AppColors.softEmerald,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 160,
                  height: 12,
                  decoration: BoxDecoration(
                    color: h.AppColors.ivoryBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 100,
                  height: 10,
                  decoration: BoxDecoration(
                    color: h.AppColors.ivoryBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 10,
                      decoration: BoxDecoration(
                        color: h.AppColors.ivoryBorder,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 40,
                      height: 10,
                      decoration: BoxDecoration(
                        color: h.AppColors.ivoryBorder,
                        borderRadius: BorderRadius.circular(4),
                      ),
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