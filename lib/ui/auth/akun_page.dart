import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../heritage/core/theme.dart' as h;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import 'auth_view_model.dart';
import 'tentang_page.dart';

class AkunPage extends StatelessWidget {
  const AkunPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    if (!vm.loggedIn) {
      return Scaffold(
        backgroundColor: h.AppColors.warmIvory,
        appBar: AppBar(
          backgroundColor: h.AppColors.warmIvory,
          foregroundColor: h.AppColors.darkGreen,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Akun',
            style: h.AppTheme.serif(
              size: 20,
              color: h.AppColors.darkGreen,
            ),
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
              child: hc.EmptyStateView(
                icon: Icons.person_outline_rounded,
                title: 'Kamu belum masuk',
                subtitle:
                    'Masuk untuk melihat rencana tersimpan, memberi rating, dan mengelola akun.',
                actionLabel: 'Masuk / Daftar',
                onAction: () => context.push('/login'),
              ),
            ),
          ],
        ),
      );
    }

    final nama = vm.user?.displayName?.trim();
    final tampilNama = (nama == null || nama.isEmpty)
        ? (vm.user?.email ?? 'Pengguna')
        : nama;
    final email = vm.user?.email ?? '-';
    final inisial = tampilNama.substring(0, 1).toUpperCase();

    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: h.AppColors.warmIvory,
        foregroundColor: h.AppColors.darkGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Akun & Preferensi',
          style: h.AppTheme.serif(
            size: 20,
            color: h.AppColors.darkGreen,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          const hm.PucukRebungBorder(
            height: 5,
            flip: true,
            innerColor: h.AppColors.warmIvory,
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                hc.HeritageCard(
                  enterIndex: 0,
                  color: h.AppColors.darkGreen,
                  borderColor: h.AppColors.antiqueGold,
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              h.AppColors.antiqueGold,
                              h.AppColors.lightGold,
                            ],
                          ),
                          border: Border.all(
                            color: h.AppColors.warmIvory,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          inisial,
                          style: h.AppTheme.serif(
                            size: 24,
                            color: h.AppColors.deepNight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: h.alphaColor(
                                  h.AppColors.antiqueGold,
                                  0.24,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                vm.isAdmin
                                    ? 'ADMIN'
                                    : 'WISATAWAN',
                                style: h.AppTheme.sans(
                                  size: 10,
                                  weight: FontWeight.w800,
                                  color: h.AppColors.lightGold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              tampilNama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: h.AppTheme.serif(
                                size: 20,
                                color: h.AppColors.warmIvory,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: h.AppTheme.sans(
                                size: 12,
                                color: h.alphaColor(
                                  h.AppColors.warmIvory,
                                  0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                hc.HeritageCard(
                  enterIndex: 2,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _MenuTile(
                        icon: Icons.map_outlined,
                        title: 'Rencana Tersimpan',
                        subtitle: 'Lihat rencana perjalanan yang disimpan',
                        onTap: () => context.push('/rencana/tersimpan'),
                      ),
                      if (vm.isAdmin) ...[
                        const Divider(
                          height: 1,
                          color: h.AppColors.ivoryBorder,
                        ),
                        _MenuTile(
                          icon: Icons.admin_panel_settings_outlined,
                          title: 'Panel Admin',
                          subtitle: 'Kelola data tempat dan event',
                          onTap: () => context.push('/admin'),
                        ),
                      ],
                      const Divider(
                        height: 1,
                        color: h.AppColors.ivoryBorder,
                      ),
                      _MenuTile(
                        icon: Icons.info_outline,
                        title: 'Tentang Aplikasi',
                        subtitle: 'Versi $appVersion',
                        onTap: () => context.push('/tentang'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                hc.HeritageCard(
                  enterIndex: 3,
                  padding: EdgeInsets.zero,
                  child: _MenuTile(
                    icon: Icons.logout_rounded,
                    title: 'Keluar',
                    subtitle: 'Keluar dari akun',
                    danger: true,
                    onTap: vm.logout,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? h.AppColors.danger : h.AppColors.emerald;
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: h.alphaColor(color, 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: h.AppTheme.sans(
          size: 14,
          weight: FontWeight.w700,
          color: danger ? h.AppColors.danger : h.AppColors.darkGreen,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: h.AppTheme.sans(
          size: 11.5,
          color: h.AppColors.muted,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: h.AppColors.antiqueGold,
      ),
      onTap: onTap,
    );
  }
}