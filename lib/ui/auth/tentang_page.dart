import 'package:flutter/material.dart';

// Samakan dengan version: di pubspec.yaml (tanpa bagian +build).
const String appVersion = '1.0.0';

class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.sailing, size: 64),
          const SizedBox(height: 8),
          Center(
            child: Text('PinangMate', style: textTheme.titleLarge),
          ),
          Center(child: Text('Versi $appVersion')),
          const SizedBox(height: 16),
          const Text(
            'PinangMate membantu wisatawan dan warga menjelajahi '
            'Tanjungpinang: wisata, kuliner, penginapan, dan event, '
            'serta menyusun rencana liburan sesuai anggaran dan minat.',
          ),
          const SizedBox(height: 16),
          Text('Kredit', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text('Peta © OpenStreetMap contributors'),
          const Text('Data tempat dikurasi oleh tim PinangMate.'),
        ],
      ),
    );
  }
}