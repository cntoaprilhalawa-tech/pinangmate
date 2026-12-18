import 'package:flutter/material.dart';

import '../heritage/core/theme.dart' as h;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;

// Samakan dengan version: di pubspec.yaml (tanpa bagian +build).
const String appVersion = '1.0.0';

class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: h.AppColors.warmIvory,
        foregroundColor: h.AppColors.darkGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Tentang',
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
              children: [
                const Center(
                  child: hm.PinangMateCrest(size: 84, animated: true),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'PinangMate',
                    style: h.AppTheme.serif(
                      size: 26,
                      color: h.AppColors.darkGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    'Versi $appVersion',
                    style: h.AppTheme.sans(
                      size: 12.5,
                      color: h.AppColors.muted,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                hc.HeritageCard(
                  enterIndex: 0,
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'PinangMate membantu wisatawan dan warga menjelajahi '
                    'Tanjungpinang: wisata, kuliner, penginapan, dan event, '
                    'serta menyusun rencana liburan sesuai anggaran dan minat.',
                    style: h.AppTheme.sans(
                      size: 13.5,
                      color: h.AppColors.ink,
                      height: 1.55,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                hc.HeritageCard(
                  enterIndex: 1,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kredit',
                        style: h.AppTheme.serif(
                          size: 16,
                          color: h.AppColors.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.map_outlined,
                            size: 18,
                            color: h.AppColors.emerald,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Peta © OpenStreetMap contributors',
                              style: h.AppTheme.sans(
                                size: 12.5,
                                color: h.AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: h.AppColors.emerald,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Data tempat dikurasi oleh tim PinangMate.',
                              style: h.AppTheme.sans(
                                size: 12.5,
                                color: h.AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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