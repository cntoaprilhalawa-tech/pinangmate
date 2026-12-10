import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'auth_view_model.dart';
import 'tentang_page.dart';

class AkunPage extends StatelessWidget {
  const AkunPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    if (!vm.loggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Akun')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Kamu belum masuk'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.push('/login'),
                child: const Text('Masuk / Daftar'),
              ),
            ],
          ),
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
      appBar: AppBar(title: const Text('Akun')),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(
              radius: 32,
              child: Text(inisial, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              tampilNama,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Center(child: Text(email)),
          const SizedBox(height: 16),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('Rencana Tersimpan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/rencana/tersimpan'),
          ),
          if (vm.isAdmin)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('Panel Admin'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/admin'),
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Tentang Aplikasi'),
            subtitle: const Text('Versi $appVersion'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/tentang'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: vm.logout,
          ),
        ],
      ),
    );
  }
}