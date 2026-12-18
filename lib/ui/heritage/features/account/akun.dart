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

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditDialog(BuildContext context, PinangMateStore store) {
    final TextEditingController nameCtrl =
        TextEditingController(text: store.user.nama);
    final TextEditingController cityCtrl =
        TextEditingController(text: store.user.kotaAsal);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ubah Profil', style: AppTheme.serif(size: 19)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Lengkap'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cityCtrl,
              decoration: const InputDecoration(labelText: 'Kota Asal'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              store.updateProfile(nama: nameCtrl.text, kotaAsal: cityCtrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();
    final UserAccount user = store.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Akun & Preferensi')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 30),
        children: [
          const PucukRebungBorder(height: 4, flip: true),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                HeritageCard(
                  enterIndex: 0,
                  color: AppColors.darkGreen,
                  borderColor: AppColors.antiqueGold,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const PinangMateCrest(size: 62),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color:
                                        alphaColor(AppColors.antiqueGold, 0.24),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    user.isLoggedIn
                                        ? user.peran.toUpperCase()
                                        : 'MODE TAMU',
                                    style: AppTheme.sans(
                                        size: 10,
                                        weight: FontWeight.w800,
                                        color: AppColors.lightGold),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(user.nama,
                                    style: AppTheme.serif(
                                        size: 20, color: AppColors.warmIvory)),
                                Text(
                                  user.isLoggedIn
                                      ? '${user.email} · ${user.kotaAsal}'
                                      : 'Masuk untuk mencoba akun Wisatawan / Admin',
                                  style: AppTheme.sans(
                                      size: 12,
                                      color:
                                          alphaColor(AppColors.warmIvory, 0.8)),
                                ),
                              ],
                            ),
                          ),
                          if (user.isLoggedIn)
                            IconButton(
                              onPressed: () => _showEditDialog(context, store),
                              icon: const Icon(Icons.edit_outlined,
                                  color: AppColors.lightGold),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _AccountStat(
                              label: 'Favorit',
                              value: '${store.favorites.length}'),
                          _AccountStat(
                              label: 'Rencana', value: '${store.plans.length}'),
                          _AccountStat(
                              label: 'Notifikasi',
                              value: '${store.unreadNotificationCount}'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                HeritageCard(
                  enterIndex: 2,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _MenuTile(
                        icon: Icons.favorite_outline_rounded,
                        title: 'Destinasi Favorit',
                        subtitle: '${store.favorites.length} lokasi tersimpan',
                        onTap: () => context.push('/favorites'),
                      ),
                      const Divider(height: 1),
                      _MenuTile(
                        icon: Icons.notifications_outlined,
                        title: 'Notifikasi',
                        subtitle:
                            '${store.unreadNotificationCount} pesan belum dibaca',
                        onTap: () => context.push('/notifications'),
                      ),
                      const Divider(height: 1),
                      _MenuTile(
                        icon: Icons.admin_panel_settings_outlined,
                        title: 'Panel Admin Demo (CRUD)',
                        subtitle:
                            'Tambah, ubah, aktif/nonaktif & hapus item lokal',
                        onTap: () => context.push('/admin'),
                      ),
                      const Divider(height: 1),
                      _MenuTile(
                        icon: Icons.restart_alt_rounded,
                        title: 'Reset Data Demo',
                        subtitle:
                            'Kembalikan item & notifikasi ke kondisi awal',
                        onTap: () async {
                          await store.resetDemoData();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Data demo berhasil direset.')),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (user.isLoggedIn)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        store.logout();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Berhasil keluar dari akun demo.')),
                        );
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Keluar Akun Demo'),
                    ),
                  )
                else
                  GoldButton(
                    label: 'Masuk / Daftar Akun Demo',
                    icon: Icons.login_rounded,
                    onPressed: () => context.push('/login'),
                  ),
                const SizedBox(height: 18),
                Text(
                  'PinangMate_Layout_Testing v1.0.0\nDesain: Pesona Melayu – Modern Heritage',
                  textAlign: TextAlign.center,
                  style: AppTheme.sans(
                      size: 11.5, color: AppColors.muted, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountStat extends StatelessWidget {
  final String label;
  final String value;

  const _AccountStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: alphaColor(AppColors.warmIvory, 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: alphaColor(AppColors.lightGold, 0.25)),
        ),
        child: Column(
          children: [
            if (int.tryParse(value) != null)
              CountUp(
                value: int.parse(value),
                style: AppTheme.serif(size: 20, color: AppColors.lightGold),
              )
            else
              Text(value,
                  style: AppTheme.serif(size: 20, color: AppColors.lightGold)),
            Text(label,
                style: AppTheme.sans(size: 11, color: AppColors.warmIvory)),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
            color: AppColors.softEmerald, shape: BoxShape.circle),
        child: Icon(icon, color: AppColors.emerald, size: 20),
      ),
      title: Text(title,
          style: AppTheme.sans(
              size: 14, weight: FontWeight.w700, color: AppColors.darkGreen)),
      subtitle: Text(subtitle,
          style: AppTheme.sans(size: 11.5, color: AppColors.muted)),
      trailing:
          const Icon(Icons.chevron_right_rounded, color: AppColors.antiqueGold),
      onTap: onTap,
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();
    final List<Item> favs = store.favoriteItems;

    return Scaffold(
      appBar: AppBar(title: const Text('Destinasi Favorit')),
      body: favs.isEmpty
          ? EmptyStateView(
              icon: Icons.favorite_border_rounded,
              title: 'Belum ada favorit',
              subtitle:
                  'Tekan ikon hati pada destinasi, kuliner, atau event untuk menyimpannya di sini.',
              actionLabel: 'Jelajah Sekarang',
              onAction: () => context.go('/explore'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                final Item item = favs[idx];
                return HeritageCard(
                  enterIndex: idx,
                  padding: const EdgeInsets.all(10),
                  onTap: () => context.push('/item/${item.id}'),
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
                            CategoryBadge(kategori: item.kategori),
                            const SizedBox(height: 4),
                            Text(item.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.sans(
                                    size: 14,
                                    weight: FontWeight.w700,
                                    color: AppColors.darkGreen)),
                            Text(formatPrice(item.harga),
                                style: AppTheme.sans(
                                    size: 12,
                                    color: AppColors.emerald,
                                    weight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.favorite_rounded,
                            color: AppColors.antiqueGold),
                        onPressed: () => store.toggleFavorite(item.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();
    final List<AppNotification> list = store.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (store.unreadNotificationCount > 0)
            TextButton(
              onPressed: store.markAllNotificationsRead,
              child: const Text('Tandai Dibaca',
                  style: TextStyle(color: AppColors.lightGold)),
            ),
        ],
      ),
      body: list.isEmpty
          ? const EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: 'Tidak ada notifikasi',
              subtitle:
                  'Info event dan perubahan itinerary akan tampil di sini.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final AppNotification n = list[idx];
                return HeritageCard(
                  enterIndex: idx,
                  color: n.dibaca ? AppColors.white : AppColors.softEmerald,
                  borderColor: n.dibaca
                      ? AppColors.ivoryBorder
                      : alphaColor(AppColors.emerald, 0.35),
                  onTap: () {
                    store.markNotificationRead(n.id);
                    if (n.routeTarget.startsWith('/item/') ||
                        n.routeTarget.startsWith('/plan/')) {
                      context.push(n.routeTarget);
                    } else {
                      context.go(n.routeTarget);
                    }
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(top: 5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: n.dibaca
                              ? Colors.transparent
                              : AppColors.antiqueGold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.judul,
                                style: AppTheme.sans(
                                    size: 13.5,
                                    weight: FontWeight.w700,
                                    color: AppColors.darkGreen)),
                            const SizedBox(height: 3),
                            Text(n.pesan,
                                style: AppTheme.sans(
                                    size: 12.5,
                                    color: AppColors.muted,
                                    height: 1.4)),
                            const SizedBox(height: 5),
                            Text(formatWaktuRelatif(n.waktu),
                                style: AppTheme.sans(
                                    size: 11, color: AppColors.emerald)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
